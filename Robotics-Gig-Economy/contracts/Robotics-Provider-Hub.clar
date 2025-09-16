;; RoboConnect: Decentralized Autonomous Robotics Services Marketplace Contract
;;
;; A comprehensive blockchain-based platform that facilitates secure connections between 
;; customers seeking robotics services and autonomous robotics service providers across 
;; multiple industries. The platform enables trustless transactions, automated payments 
;; through escrow systems, transparent reputation management, and comprehensive service 
;; lifecycle tracking from booking to completion.
;;
;; Core Capabilities:
;; - Decentralized provider onboarding with blockchain-verified credentials
;; - Multi-category robotics service ecosystem spanning household, industrial, security, 
;;   maintenance, and entertainment applications
;; - Trustless escrow payment infrastructure with automated fund distribution
;; - Comprehensive bidirectional reputation scoring for quality assurance
;; - Real-time service state management with validation protocols
;; - Transparent governance framework with automated platform fee collection

;; Contract error constants
(define-constant ERR-INVALID-PARAMETERS (err u4000))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u4001)) 
(define-constant ERR-PROVIDER-ALREADY-EXISTS (err u4002))
(define-constant ERR-INSUFFICIENT-FUNDS (err u4003))
(define-constant ERR-RESOURCE-NOT-FOUND (err u4004))
(define-constant ERR-SERVICE-UNAVAILABLE (err u4005))
(define-constant ERR-BOOKING-NOT-ACTIVE (err u4006))
(define-constant ERR-INVALID-STATE-TRANSITION (err u4007))
(define-constant ERR-OPERATION-ALREADY-COMPLETED (err u4008))
(define-constant ERR-RATING-OUT-OF-BOUNDS (err u4009))

;; Platform governance and configuration constants
(define-constant marketplace-owner-address tx-sender)
(define-constant platform-commission-basis-points u250) ;; 2.5% marketplace commission

;; Robotics service category identifiers
(define-constant household-automation-services u100)
(define-constant logistics-and-delivery-services u200)
(define-constant security-monitoring-services u300)
(define-constant maintenance-and-repair-services u400)
(define-constant entertainment-robotics-services u500)

;; Service booking lifecycle status codes
(define-constant awaiting-provider-acceptance u10)
(define-constant provider-acceptance-confirmed u20)
(define-constant service-execution-in-progress u30)
(define-constant service-delivery-completed u40)
(define-constant booking-cancelled-by-user u50)
(define-constant dispute-resolution-pending u60)

;; Platform state management variables
(define-data-var unique-service-identifier-counter uint u1000)
(define-data-var unique-booking-identifier-counter uint u2000)
(define-data-var accumulated-platform-commission uint u0)

;; Robotics service provider comprehensive profiles
(define-map registered-robotics-providers
  principal
  {
    provider-business-name: (string-ascii 50),
    detailed-service-description: (string-ascii 200),
    account-active-status: bool,
    lifetime-earnings-in-ustx: uint,
    total-services-published: uint,
    aggregated-reputation-points: uint,
    completed-customer-reviews: uint,
    blockchain-registration-height: uint
  }
)

;; Comprehensive service listings in the marketplace
(define-map published-service-offerings
  uint
  {
    service-provider-address: principal,
    service-listing-title: (string-ascii 100),
    comprehensive-service-description: (string-ascii 300),
    robotics-service-category: uint,
    hourly-service-rate-ustx: uint,
    service-availability-status: bool,
    listing-creation-block-height: uint,
    successful-booking-completions: uint,
    total-rating-score-accumulation: uint,
    customer-review-submissions: uint
  }
)

;; Customer booking records with complete transaction history
(define-map customer-service-bookings
  uint
  {
    referenced-service-identifier: uint,
    booking-customer-address: principal,
    assigned-provider-address: principal,
    service-commencement-block: uint,
    requested-service-duration-hours: uint,
    calculated-total-payment-ustx: uint,
    calculated-platform-fee-ustx: uint,
    booking-lifecycle-status: uint,
    booking-creation-block-height: uint,
    service-completion-block-height: (optional uint),
    customer-satisfaction-rating: (optional uint),
    provider-experience-rating: (optional uint)
  }
)

;; Secure escrow payment management system
(define-map booking-payment-escrow-vault
  uint  ;; booking-identifier-key
  uint  ;; secured-escrow-amount-ustx
)

;; Provider service publication tracking
(define-map provider-published-service-count
  principal
  uint
)

;; Platform utility and validation functions
(define-private (verify-marketplace-owner-authorization)
  (is-eq tx-sender marketplace-owner-address)
)

(define-private (compute-platform-commission-amount (total-payment-amount uint))
  (/ (* total-payment-amount platform-commission-basis-points) u10000)
)

(define-private (generate-next-service-identifier)
  (let ((current-service-id (var-get unique-service-identifier-counter)))
    (var-set unique-service-identifier-counter (+ current-service-id u1))
    current-service-id
  )
)

(define-private (generate-next-booking-identifier)
  (let ((current-booking-id (var-get unique-booking-identifier-counter)))
    (var-set unique-booking-identifier-counter (+ current-booking-id u1))
    current-booking-id
  )
)

(define-private (validate-robotics-service-category (category-code uint))
  (or (is-eq category-code household-automation-services)
      (is-eq category-code logistics-and-delivery-services)
      (is-eq category-code security-monitoring-services)
      (is-eq category-code maintenance-and-repair-services)
      (is-eq category-code entertainment-robotics-services))
)

(define-private (validate-rating-score-bounds (rating-value uint))
  (and (>= rating-value u1) (<= rating-value u5))
)

(define-private (validate-non-empty-string-input (input-text (string-ascii 300)))
  (> (len input-text) u0)
)

;; Provider registration and profile management functions
(define-public (register-new-robotics-provider 
  (business-name (string-ascii 50)) 
  (service-description (string-ascii 200)))
  (let ((provider-wallet-address tx-sender))
    (asserts! (is-none (map-get? registered-robotics-providers provider-wallet-address)) 
              ERR-PROVIDER-ALREADY-EXISTS)
    (asserts! (validate-non-empty-string-input business-name) ERR-INVALID-PARAMETERS)
    (asserts! (validate-non-empty-string-input service-description) ERR-INVALID-PARAMETERS)
    
    (ok (map-set registered-robotics-providers provider-wallet-address {
      provider-business-name: business-name,
      detailed-service-description: service-description,
      account-active-status: true,
      lifetime-earnings-in-ustx: u0,
      total-services-published: u0,
      aggregated-reputation-points: u0,
      completed-customer-reviews: u0,
      blockchain-registration-height: block-height
    }))
  )
)

(define-public (update-provider-business-profile 
  (updated-business-name (string-ascii 50)) 
  (updated-service-description (string-ascii 200)) 
  (new-account-status bool))
  (let ((existing-provider-profile (unwrap! (map-get? registered-robotics-providers tx-sender) 
                                            ERR-RESOURCE-NOT-FOUND)))
    (asserts! (validate-non-empty-string-input updated-business-name) ERR-INVALID-PARAMETERS)
    (asserts! (validate-non-empty-string-input updated-service-description) ERR-INVALID-PARAMETERS)
    
    (ok (map-set registered-robotics-providers tx-sender 
                 (merge existing-provider-profile {
                   provider-business-name: updated-business-name,
                   detailed-service-description: updated-service-description,
                   account-active-status: new-account-status
                 })))
  )
)

;; Service listing creation and management functions
(define-public (publish-new-service-listing 
  (service-title (string-ascii 100)) 
  (service-description (string-ascii 300)) 
  (category-type uint) 
  (hourly-rate-in-ustx uint))
  (let (
    (new-service-id (generate-next-service-identifier))
    (provider-wallet-address tx-sender)
    (provider-account-details (unwrap! (map-get? registered-robotics-providers provider-wallet-address) 
                                       ERR-RESOURCE-NOT-FOUND))
    (current-published-count (default-to u0 (map-get? provider-published-service-count provider-wallet-address)))
  )
    (asserts! (get account-active-status provider-account-details) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-non-empty-string-input service-title) ERR-INVALID-PARAMETERS)
    (asserts! (validate-non-empty-string-input service-description) ERR-INVALID-PARAMETERS)
    (asserts! (> hourly-rate-in-ustx u0) ERR-INVALID-PARAMETERS)
    (asserts! (validate-robotics-service-category category-type) ERR-INVALID-PARAMETERS)
    
    ;; Create comprehensive service listing record
    (map-set published-service-offerings new-service-id {
      service-provider-address: provider-wallet-address,
      service-listing-title: service-title,
      comprehensive-service-description: service-description,
      robotics-service-category: category-type,
      hourly-service-rate-ustx: hourly-rate-in-ustx,
      service-availability-status: true,
      listing-creation-block-height: block-height,
      successful-booking-completions: u0,
      total-rating-score-accumulation: u0,
      customer-review-submissions: u0
    })
    
    ;; Update provider service publication statistics
    (map-set provider-published-service-count provider-wallet-address (+ current-published-count u1))
    
    (map-set registered-robotics-providers provider-wallet-address 
             (merge provider-account-details {
               total-services-published: (+ (get total-services-published provider-account-details) u1)
             }))
    
    (ok new-service-id)
  )
)

(define-public (modify-existing-service-listing 
  (service-identifier uint) 
  (updated-service-title (string-ascii 100)) 
  (updated-service-description (string-ascii 300)) 
  (updated-hourly-rate uint) 
  (updated-availability-status bool))
  (let ((existing-service-data (unwrap! (map-get? published-service-offerings service-identifier) 
                                        ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq (get service-provider-address existing-service-data) tx-sender) 
              ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-non-empty-string-input updated-service-title) ERR-INVALID-PARAMETERS)
    (asserts! (validate-non-empty-string-input updated-service-description) ERR-INVALID-PARAMETERS)
    (asserts! (> updated-hourly-rate u0) ERR-INVALID-PARAMETERS)
    
    (ok (map-set published-service-offerings service-identifier 
                 (merge existing-service-data {
                   service-listing-title: updated-service-title,
                   comprehensive-service-description: updated-service-description,
                   hourly-service-rate-ustx: updated-hourly-rate,
                   service-availability-status: updated-availability-status
                 })))
  )
)

;; Comprehensive booking management system functions
(define-public (create-new-service-booking 
  (target-service-id uint) 
  (preferred-start-block uint) 
  (requested-duration-hours uint))
  (let (
    (target-service-details (unwrap! (map-get? published-service-offerings target-service-id) 
                                     ERR-RESOURCE-NOT-FOUND))
    (new-booking-id (generate-next-booking-identifier))
    (customer-wallet-address tx-sender)
    (service-provider-address (get service-provider-address target-service-details))
    (calculated-total-cost (* (get hourly-service-rate-ustx target-service-details) requested-duration-hours))
    (calculated-commission-fee (compute-platform-commission-amount calculated-total-cost))
  )
    (asserts! (get service-availability-status target-service-details) ERR-SERVICE-UNAVAILABLE)
    (asserts! (not (is-eq customer-wallet-address service-provider-address)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> requested-duration-hours u0) ERR-INVALID-PARAMETERS)
    (asserts! (> preferred-start-block block-height) ERR-INVALID-PARAMETERS)
    
    ;; Transfer customer payment amount to secure escrow
    (try! (stx-transfer? calculated-total-cost customer-wallet-address (as-contract tx-sender)))
    
    ;; Create comprehensive booking record
    (map-set customer-service-bookings new-booking-id {
      referenced-service-identifier: target-service-id,
      booking-customer-address: customer-wallet-address,
      assigned-provider-address: service-provider-address,
      service-commencement-block: preferred-start-block,
      requested-service-duration-hours: requested-duration-hours,
      calculated-total-payment-ustx: calculated-total-cost,
      calculated-platform-fee-ustx: calculated-commission-fee,
      booking-lifecycle-status: awaiting-provider-acceptance,
      booking-creation-block-height: block-height,
      service-completion-block-height: none,
      customer-satisfaction-rating: none,
      provider-experience-rating: none
    })
    
    ;; Establish secure escrow vault
    (map-set booking-payment-escrow-vault new-booking-id calculated-total-cost)
    
    ;; Update service booking statistics
    (map-set published-service-offerings target-service-id 
             (merge target-service-details {
               successful-booking-completions: (+ (get successful-booking-completions target-service-details) u1)
             }))
    
    (ok new-booking-id)
  )
)

(define-public (accept-customer-booking-request (booking-identifier uint))
  (let ((booking-transaction-data (unwrap! (map-get? customer-service-bookings booking-identifier) 
                                           ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq (get assigned-provider-address booking-transaction-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get booking-lifecycle-status booking-transaction-data) awaiting-provider-acceptance) 
              ERR-INVALID-STATE-TRANSITION)
    
    (ok (map-set customer-service-bookings booking-identifier 
                 (merge booking-transaction-data {
                   booking-lifecycle-status: provider-acceptance-confirmed
                 })))
  )
)

(define-public (initiate-service-execution (booking-identifier uint))
  (let ((booking-transaction-data (unwrap! (map-get? customer-service-bookings booking-identifier) 
                                           ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq (get assigned-provider-address booking-transaction-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get booking-lifecycle-status booking-transaction-data) provider-acceptance-confirmed) 
              ERR-INVALID-STATE-TRANSITION)
    (asserts! (>= block-height (get service-commencement-block booking-transaction-data)) ERR-UNAUTHORIZED-ACCESS)
    
    (ok (map-set customer-service-bookings booking-identifier 
                 (merge booking-transaction-data {
                   booking-lifecycle-status: service-execution-in-progress
                 })))
  )
)

(define-public (finalize-service-completion (booking-identifier uint))
  (let (
    (booking-transaction-data (unwrap! (map-get? customer-service-bookings booking-identifier) 
                                       ERR-RESOURCE-NOT-FOUND))
    (secured-escrow-amount (unwrap! (map-get? booking-payment-escrow-vault booking-identifier) 
                                    ERR-RESOURCE-NOT-FOUND))
    (service-provider-address (get assigned-provider-address booking-transaction-data))
    (calculated-commission-amount (get calculated-platform-fee-ustx booking-transaction-data))
    (provider-net-payment (- secured-escrow-amount calculated-commission-amount))
    (provider-account-profile (unwrap! (map-get? registered-robotics-providers service-provider-address) 
                                       ERR-RESOURCE-NOT-FOUND))
  )
    (asserts! (is-eq service-provider-address tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get booking-lifecycle-status booking-transaction-data) service-execution-in-progress) 
              ERR-INVALID-STATE-TRANSITION)
    
    ;; Transfer payment to service provider
    (try! (as-contract (stx-transfer? provider-net-payment tx-sender service-provider-address)))
    
    ;; Collect platform commission
    (var-set accumulated-platform-commission 
             (+ (var-get accumulated-platform-commission) calculated-commission-amount))
    
    ;; Update booking completion status
    (map-set customer-service-bookings booking-identifier 
             (merge booking-transaction-data {
               booking-lifecycle-status: service-delivery-completed,
               service-completion-block-height: (some block-height)
             }))
    
    ;; Clear escrow vault
    (map-delete booking-payment-escrow-vault booking-identifier)
    
    ;; Update provider lifetime earnings
    (map-set registered-robotics-providers service-provider-address 
             (merge provider-account-profile {
               lifetime-earnings-in-ustx: (+ (get lifetime-earnings-in-ustx provider-account-profile) provider-net-payment)
             }))
    
    (ok true)
  )
)

(define-public (cancel-pending-booking (booking-identifier uint))
  (let (
    (booking-transaction-data (unwrap! (map-get? customer-service-bookings booking-identifier) 
                                       ERR-RESOURCE-NOT-FOUND))
    (cancellation-requester tx-sender)
    (booking-customer-address (get booking-customer-address booking-transaction-data))
    (assigned-provider-address (get assigned-provider-address booking-transaction-data))
    (current-booking-status (get booking-lifecycle-status booking-transaction-data))
    (refundable-escrow-amount (unwrap! (map-get? booking-payment-escrow-vault booking-identifier) 
                                       ERR-RESOURCE-NOT-FOUND))
  )
    ;; Validate booking identifier
    (asserts! (> booking-identifier u0) ERR-INVALID-PARAMETERS)
    
    ;; Verify cancellation authorization
    (asserts! (or (is-eq cancellation-requester booking-customer-address) 
                  (is-eq cancellation-requester assigned-provider-address)) ERR-UNAUTHORIZED-ACCESS)
    ;; Verify cancellation eligibility
    (asserts! (or (is-eq current-booking-status awaiting-provider-acceptance) 
                  (is-eq current-booking-status provider-acceptance-confirmed)) ERR-INVALID-STATE-TRANSITION)
    
    ;; Process customer refund
    (try! (as-contract (stx-transfer? refundable-escrow-amount tx-sender booking-customer-address)))
    
    ;; Update booking cancellation status
    (map-set customer-service-bookings booking-identifier 
             (merge booking-transaction-data {
               booking-lifecycle-status: booking-cancelled-by-user
             }))
    
    ;; Clear escrow vault
    (map-delete booking-payment-escrow-vault booking-identifier)
    
    (ok true)
  )
)

;; Comprehensive reputation and rating management system
(define-public (submit-service-experience-rating 
  (booking-identifier uint) 
  (experience-rating-score uint) 
  (is-customer-providing-rating bool))
  (let (
    (booking-transaction-data (unwrap! (map-get? customer-service-bookings booking-identifier) 
                                       ERR-RESOURCE-NOT-FOUND))
    (referenced-service-id (get referenced-service-identifier booking-transaction-data))
    (service-listing-data (unwrap! (map-get? published-service-offerings referenced-service-id) 
                                   ERR-RESOURCE-NOT-FOUND))
    (service-provider-address (get assigned-provider-address booking-transaction-data))
    (provider-reputation-profile (unwrap! (map-get? registered-robotics-providers service-provider-address) 
                                          ERR-RESOURCE-NOT-FOUND))
  )
    (asserts! (is-eq (get booking-lifecycle-status booking-transaction-data) service-delivery-completed) 
              ERR-INVALID-STATE-TRANSITION)
    (asserts! (validate-rating-score-bounds experience-rating-score) ERR-RATING-OUT-OF-BOUNDS)
    
    (if is-customer-providing-rating
      (begin
        (asserts! (is-eq (get booking-customer-address booking-transaction-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-none (get customer-satisfaction-rating booking-transaction-data)) ERR-OPERATION-ALREADY-COMPLETED)
        
        ;; Update booking with customer satisfaction rating
        (map-set customer-service-bookings booking-identifier 
                 (merge booking-transaction-data {
                   customer-satisfaction-rating: (some experience-rating-score)
                 }))
        
        ;; Update service listing rating accumulation
        (map-set published-service-offerings referenced-service-id 
                 (merge service-listing-data {
                   total-rating-score-accumulation: (+ (get total-rating-score-accumulation service-listing-data) experience-rating-score),
                   customer-review-submissions: (+ (get customer-review-submissions service-listing-data) u1)
                 }))
        
        ;; Update provider reputation profile
        (map-set registered-robotics-providers service-provider-address 
                 (merge provider-reputation-profile {
                   aggregated-reputation-points: (+ (get aggregated-reputation-points provider-reputation-profile) experience-rating-score),
                   completed-customer-reviews: (+ (get completed-customer-reviews provider-reputation-profile) u1)
                 }))
      )
      (begin
        (asserts! (is-eq service-provider-address tx-sender) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-none (get provider-experience-rating booking-transaction-data)) ERR-OPERATION-ALREADY-COMPLETED)
        
        ;; Update booking with provider experience rating
        (map-set customer-service-bookings booking-identifier 
                 (merge booking-transaction-data {
                   provider-experience-rating: (some experience-rating-score)
                 }))
      )
    )
    
    (ok true)
  )
)

;; Platform administration and financial management
(define-public (withdraw-accumulated-platform-commission (withdrawal-amount uint))
  (begin
    (asserts! (verify-marketplace-owner-authorization) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= withdrawal-amount (var-get accumulated-platform-commission)) 
              ERR-INSUFFICIENT-FUNDS)
    
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender marketplace-owner-address)))
    (var-set accumulated-platform-commission 
             (- (var-get accumulated-platform-commission) withdrawal-amount))
    
    (ok true)
  )
)

;; Comprehensive read-only query interface functions
(define-read-only (get-provider-account-profile (provider-wallet-address principal))
  (map-get? registered-robotics-providers provider-wallet-address)
)

(define-read-only (get-service-listing-details (service-identifier uint))
  (map-get? published-service-offerings service-identifier)
)

(define-read-only (get-booking-transaction-information (booking-identifier uint))
  (map-get? customer-service-bookings booking-identifier)
)

(define-read-only (calculate-provider-average-reputation-score (provider-wallet-address principal))
  (match (map-get? registered-robotics-providers provider-wallet-address)
    provider-reputation-data
      (if (> (get completed-customer-reviews provider-reputation-data) u0)
        (some (/ (get aggregated-reputation-points provider-reputation-data) 
                 (get completed-customer-reviews provider-reputation-data)))
        none
      )
    none
  )
)

(define-read-only (calculate-service-average-customer-rating (service-identifier uint))
  (match (map-get? published-service-offerings service-identifier)
    service-rating-data
      (if (> (get customer-review-submissions service-rating-data) u0)
        (some (/ (get total-rating-score-accumulation service-rating-data) 
                 (get customer-review-submissions service-rating-data)))
        none
      )
    none
  )
)

(define-read-only (get-current-platform-commission-balance)
  (var-get accumulated-platform-commission)
)

(define-read-only (get-booking-escrow-vault-amount (booking-identifier uint))
  (map-get? booking-payment-escrow-vault booking-identifier)
)

(define-read-only (get-provider-total-published-services (provider-wallet-address principal))
  (default-to u0 (map-get? provider-published-service-count provider-wallet-address))
)

(define-read-only (verify-provider-registration-status (provider-wallet-address principal))
  (is-some (map-get? registered-robotics-providers provider-wallet-address))
)

(define-read-only (get-comprehensive-platform-analytics)
  {
    total-commission-collected: (var-get accumulated-platform-commission),
    next-service-id-counter: (var-get unique-service-identifier-counter),
    next-booking-id-counter: (var-get unique-booking-identifier-counter),
    platform-commission-rate-basis-points: platform-commission-basis-points
  }
)