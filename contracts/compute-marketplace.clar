;; ComputeX - Blockchain Compute Marketplace
;; A decentralized marketplace for renting compute power using tokens

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant PLATFORM-FEE-PERCENT u250) ;; 2.5% platform fee (250 basis points)
(define-constant MIN-JOB-PAYMENT u100) ;; Minimum job payment in tokens
(define-constant MAX-JOB-DURATION u86400) ;; Maximum job duration in seconds (24 hours)

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROVIDER-NOT-FOUND (err u101))
(define-constant ERR-JOB-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-JOB-ALREADY-ACCEPTED (err u105))
(define-constant ERR-JOB-NOT-AVAILABLE (err u106))
(define-constant ERR-INVALID-JOB-STATE (err u107))
(define-constant ERR-PROVIDER-ALREADY-EXISTS (err u108))
(define-constant ERR-INVALID-PARAMETERS (err u109))
(define-constant ERR-JOB-EXPIRED (err u110))

;; Data variables
(define-data-var next-job-id uint u1)
(define-data-var next-provider-id uint u1)
(define-data-var total-platform-fees uint u0)

;; Data maps
(define-map providers principal {
    provider-id: uint,
    description: (string-ascii 500),
    hourly-rate: uint,
    compute-tags: (string-ascii 200),
    total-jobs: uint,
    completed-jobs: uint,
    rating-sum: uint,
    rating-count: uint,
    is-active: bool,
    registered-at: uint
})

(define-map jobs uint {
    job-id: uint,
    poster: principal,
    provider: (optional principal),
    title: (string-ascii 200),
    description: (string-ascii 500),
    payment-amount: uint,
    requirements: (string-ascii 300),
    duration-hours: uint,
    status: (string-ascii 20),
    created-at: uint,
    accepted-at: (optional uint),
    completed-at: (optional uint),
    escrow-amount: uint
})

(define-map user-balances principal uint)
(define-map job-ratings uint {
    provider-rating: uint,
    poster-rating: uint,
    comments: (string-ascii 500)
})

(define-map provider-jobs principal (list 50 uint))
(define-map user-jobs principal (list 50 uint))

;; Read-only functions

;; Get provider information
(define-read-only (get-provider-info (provider principal))
    (map-get? providers provider)
)

;; Get job details
(define-read-only (get-job-details (job-id uint))
    (map-get? jobs job-id)
)

;; Get user balance
(define-read-only (get-user-balance (user principal))
    (default-to u0 (map-get? user-balances user))
)

;; Get provider rating
(define-read-only (get-provider-rating (provider principal))
    (match (map-get? providers provider)
        provider-data
        (if (> (get rating-count provider-data) u0)
            (/ (get rating-sum provider-data) (get rating-count provider-data))
            u0)
        u0)
)

;; Get available jobs (simplified - returns first 10 available jobs)
(define-read-only (get-available-jobs)
    (let ((current-job-id (var-get next-job-id)))
        (fold check-available-job 
            (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)
            (list))
    )
)

;; Helper function for get-available-jobs
(define-read-only (check-available-job (job-id uint) (acc (list 10 uint)))
    (match (map-get? jobs job-id)
        job-data
        (if (is-eq (get status job-data) "available")
            (unwrap-panic (as-max-len? (append acc job-id) u10))
            acc)
        acc)
)

;; Get jobs for a provider
(define-read-only (get-provider-jobs (provider principal))
    (default-to (list) (map-get? provider-jobs provider))
)

;; Get jobs for a user
(define-read-only (get-user-jobs (user principal))
    (default-to (list) (map-get? user-jobs user))
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    {
        total-jobs: (- (var-get next-job-id) u1),
        total-providers: (- (var-get next-provider-id) u1),
        platform-fees-collected: (var-get total-platform-fees)
    }
)

;; Public functions

;; Register as a compute provider
(define-public (register-provider (description (string-ascii 500)) (hourly-rate uint) (compute-tags (string-ascii 200)))
    (let ((provider-id (var-get next-provider-id)))
        (asserts! (is-none (map-get? providers tx-sender)) ERR-PROVIDER-ALREADY-EXISTS)
        (asserts! (> hourly-rate u0) ERR-INVALID-PARAMETERS)
        (asserts! (> (len description) u0) ERR-INVALID-PARAMETERS)
        
        (map-set providers tx-sender {
            provider-id: provider-id,
            description: description,
            hourly-rate: hourly-rate,
            compute-tags: compute-tags,
            total-jobs: u0,
            completed-jobs: u0,
            rating-sum: u0,
            rating-count: u0,
            is-active: true,
            registered-at: stacks-block-height
        })
        
        (var-set next-provider-id (+ provider-id u1))
        (ok provider-id)
    )
)

;; Update provider information
(define-public (update-provider-info (description (string-ascii 500)) (hourly-rate uint) (compute-tags (string-ascii 200)) (is-active bool))
    (match (map-get? providers tx-sender)
        provider-data
        (begin
            (asserts! (> hourly-rate u0) ERR-INVALID-PARAMETERS)
            (asserts! (> (len description) u0) ERR-INVALID-PARAMETERS)
            
            (map-set providers tx-sender (merge provider-data {
                description: description,
                hourly-rate: hourly-rate,
                compute-tags: compute-tags,
                is-active: is-active
            }))
            (ok true)
        )
        ERR-PROVIDER-NOT-FOUND
    )
)

;; Deposit tokens for job payments
(define-public (deposit-tokens (amount uint))
    (begin
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        ;; In a real implementation, this would involve actual token transfers
        ;; For this demo, we simulate token deposits
        (let ((current-balance (get-user-balance tx-sender)))
            (map-set user-balances tx-sender (+ current-balance amount))
            (ok amount)
        )
    )
)

;; Withdraw tokens
(define-public (withdraw-tokens (amount uint))
    (let ((current-balance (get-user-balance tx-sender)))
        (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        (map-set user-balances tx-sender (- current-balance amount))
        (ok amount)
    )
)

;; Post a compute job
(define-public (post-job (title (string-ascii 200)) (description (string-ascii 500)) (payment-amount uint) (requirements (string-ascii 300)) (duration-hours uint))
    (let (
        (job-id (var-get next-job-id))
        (user-balance (get-user-balance tx-sender))
        (platform-fee (/ (* payment-amount PLATFORM-FEE-PERCENT) u10000))
        (total-cost (+ payment-amount platform-fee))
    )
        (asserts! (>= payment-amount MIN-JOB-PAYMENT) ERR-INVALID-AMOUNT)
        (asserts! (>= user-balance total-cost) ERR-INSUFFICIENT-BALANCE)
        (asserts! (> duration-hours u0) ERR-INVALID-PARAMETERS)
        (asserts! (<= (* duration-hours u3600) MAX-JOB-DURATION) ERR-INVALID-PARAMETERS)
        (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)
        
        ;; Deduct payment from user balance (escrow)
        (map-set user-balances tx-sender (- user-balance total-cost))
        
        ;; Create job
        (map-set jobs job-id {
            job-id: job-id,
            poster: tx-sender,
            provider: none,
            title: title,
            description: description,
            payment-amount: payment-amount,
            requirements: requirements,
            duration-hours: duration-hours,
            status: "available",
            created-at: stacks-block-height,
            accepted-at: none,
            completed-at: none,
            escrow-amount: total-cost
        })
        
        ;; Add job to user's job list
        (let ((user-job-list (get-user-jobs tx-sender)))
            (map-set user-jobs tx-sender 
                (unwrap-panic (as-max-len? (append user-job-list job-id) u50)))
        )
        
        (var-set next-job-id (+ job-id u1))
        (ok job-id)
    )
)

;; Accept a job (provider function)
(define-public (accept-job (job-id uint))
    (match (map-get? jobs job-id)
        job-data
        (match (map-get? providers tx-sender)
            provider-data
            (begin
                (asserts! (is-eq (get status job-data) "available") ERR-JOB-NOT-AVAILABLE)
                (asserts! (get is-active provider-data) ERR-NOT-AUTHORIZED)
                
                ;; Update job status and assign provider
                (map-set jobs job-id (merge job-data {
                    provider: (some tx-sender),
                    status: "in-progress",
                    accepted-at: (some stacks-block-height)
                }))
                
                ;; Update provider stats
                (map-set providers tx-sender (merge provider-data {
                    total-jobs: (+ (get total-jobs provider-data) u1)
                }))
                
                ;; Add job to provider's job list
                (let ((provider-job-list (get-provider-jobs tx-sender)))
                    (map-set provider-jobs tx-sender 
                        (unwrap-panic (as-max-len? (append provider-job-list job-id) u50)))
                )
                
                (ok true)
            )
            ERR-PROVIDER-NOT-FOUND
        )
        ERR-JOB-NOT-FOUND
    )
)

;; Complete a job (provider function)
(define-public (complete-job (job-id uint))
    (match (map-get? jobs job-id)
        job-data
        (begin
            (asserts! (is-eq (some tx-sender) (get provider job-data)) ERR-NOT-AUTHORIZED)
            (asserts! (is-eq (get status job-data) "in-progress") ERR-INVALID-JOB-STATE)
            
            ;; Update job status
            (map-set jobs job-id (merge job-data {
                status: "completed",
                completed-at: (some stacks-block-height)
            }))
            
            ;; Process payment
            (process-job-payment job-id)
        )
        ERR-JOB-NOT-FOUND
    )
)

;; Cancel a job (poster function)
(define-public (cancel-job (job-id uint))
    (match (map-get? jobs job-id)
        job-data
        (begin
            (asserts! (is-eq tx-sender (get poster job-data)) ERR-NOT-AUTHORIZED)
            (asserts! (is-eq (get status job-data) "available") ERR-INVALID-JOB-STATE)
            
            ;; Update job status
            (map-set jobs job-id (merge job-data {
                status: "cancelled"
            }))
            
            ;; Refund escrowed amount to poster
            (let ((poster-balance (get-user-balance (get poster job-data))))
                (map-set user-balances (get poster job-data) 
                    (+ poster-balance (get escrow-amount job-data)))
            )
            
            (ok true)
        )
        ERR-JOB-NOT-FOUND
    )
)

;; Rate a completed job
(define-public (rate-job (job-id uint) (provider-rating uint) (comments (string-ascii 500)))
    (match (map-get? jobs job-id)
        job-data
        (begin
            (asserts! (is-eq tx-sender (get poster job-data)) ERR-NOT-AUTHORIZED)
            (asserts! (is-eq (get status job-data) "completed") ERR-INVALID-JOB-STATE)
            (asserts! (<= provider-rating u5) ERR-INVALID-PARAMETERS)
            (asserts! (> provider-rating u0) ERR-INVALID-PARAMETERS)
            
            ;; Store rating
            (map-set job-ratings job-id {
                provider-rating: provider-rating,
                poster-rating: u5, ;; Default poster rating
                comments: comments
            })
            
            ;; Update provider rating
            (match (get provider job-data)
                provider-principal
                (match (map-get? providers provider-principal)
                    provider-data
                    (map-set providers provider-principal (merge provider-data {
                        rating-sum: (+ (get rating-sum provider-data) provider-rating),
                        rating-count: (+ (get rating-count provider-data) u1)
                    }))
                    false
                )
                false
            )
            
            (ok true)
        )
        ERR-JOB-NOT-FOUND
    )
)

;; Private functions

;; Process payment for completed job
(define-private (process-job-payment (job-id uint))
    (match (map-get? jobs job-id)
        job-data
        (let (
            (payment-amount (get payment-amount job-data))
            (platform-fee (/ (* payment-amount PLATFORM-FEE-PERCENT) u10000))
            (provider-payment (- payment-amount platform-fee))
        )
            ;; Pay provider
            (match (get provider job-data)
                provider-principal
                (let ((provider-balance (get-user-balance provider-principal)))
                    (map-set user-balances provider-principal 
                        (+ provider-balance provider-payment))
                    
                    ;; Update provider completed jobs count
                    (match (map-get? providers provider-principal)
                        provider-data
                        (map-set providers provider-principal (merge provider-data {
                            completed-jobs: (+ (get completed-jobs provider-data) u1)
                        }))
                        false
                    )
                )
                false
            )
            
            ;; Add to platform fees
            (var-set total-platform-fees (+ (var-get total-platform-fees) platform-fee))
            
            (ok true)
        )
        ERR-JOB-NOT-FOUND
    )
)

;; Admin function to withdraw platform fees (only contract owner)
(define-public (withdraw-platform-fees (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= amount (var-get total-platform-fees)) ERR-INSUFFICIENT-BALANCE)
        
        (var-set total-platform-fees (- (var-get total-platform-fees) amount))
        (ok amount)
    )
)

