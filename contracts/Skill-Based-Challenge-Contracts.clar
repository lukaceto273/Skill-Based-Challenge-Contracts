(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-deposit (err u103))
(define-constant err-challenge-expired (err u104))
(define-constant err-challenge-active (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-invalid-proof (err u107))
(define-constant err-already-verified (err u108))

(define-map challenges
  { challenge-id: uint }
  {
    creator: principal,
    title: (string-ascii 64),
    description: (string-ascii 256),
    deposit-amount: uint,
    total-pool: uint,
    participants: uint,
    end-block: uint,
    winner: (optional principal),
    verified: bool,
    active: bool
  }
)

(define-map participants
  { challenge-id: uint, participant: principal }
  { deposited: uint, submission-hash: (optional (buff 32)) }
)

(define-map challenge-counter uint uint)

(define-data-var next-challenge-id uint u1)

(define-read-only (get-challenge (challenge-id uint))
  (map-get? challenges { challenge-id: challenge-id })
)

(define-read-only (get-participant (challenge-id uint) (participant principal))
  (map-get? participants { challenge-id: challenge-id, participant: participant })
)

(define-read-only (get-current-block-height)
  stacks-block-height
)

(define-public (create-challenge 
  (title (string-ascii 64))
  (description (string-ascii 256))
  (deposit-amount uint)
  (duration uint))
  (let ((challenge-id (var-get next-challenge-id))
        (end-block (+ stacks-block-height duration)))
    (asserts! (> deposit-amount u0) err-insufficient-deposit)
    (asserts! (> duration u0) err-challenge-expired)
    
    (map-set challenges
      { challenge-id: challenge-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        deposit-amount: deposit-amount,
        total-pool: u0,
        participants: u0,
        end-block: end-block,
        winner: none,
        verified: false,
        active: true
      }
    )
    
    (var-set next-challenge-id (+ challenge-id u1))
    (ok challenge-id)
  )
)

(define-public (join-challenge (challenge-id uint) (submission-hash (buff 32)))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
        (deposit-amount (get deposit-amount challenge))
        (participant-exists (is-some (map-get? participants { challenge-id: challenge-id, participant: tx-sender }))))
    
    (asserts! (get active challenge) err-challenge-expired)
    (asserts! (< stacks-block-height (get end-block challenge)) err-challenge-expired)
    (asserts! (not participant-exists) err-already-exists)
    
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    
    (map-set participants
      { challenge-id: challenge-id, participant: tx-sender }
      { deposited: deposit-amount, submission-hash: (some submission-hash) }
    )
    
    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge {
        total-pool: (+ (get total-pool challenge) deposit-amount),
        participants: (+ (get participants challenge) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (submit-proof 
  (challenge-id uint) 
  (participant principal) 
  (proof-hash (buff 32))
  (verification-data (buff 256)))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
        (participant-data (unwrap! (map-get? participants { challenge-id: challenge-id, participant: participant }) err-not-found)))
    
    (asserts! (or (is-eq tx-sender (get creator challenge)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (asserts! (>= stacks-block-height (get end-block challenge)) err-challenge-active)
    (asserts! (get active challenge) err-challenge-expired)
    (asserts! (not (get verified challenge)) err-already-verified)
    
    (asserts! (is-eq (unwrap! (get submission-hash participant-data) err-invalid-proof) proof-hash) err-invalid-proof)
    
    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge {
        winner: (some participant),
        verified: true,
        active: false
      })
    )
    
    (ok true)
  )
)

(define-public (claim-winnings (challenge-id uint))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
        (winner (unwrap! (get winner challenge) err-not-found)))
    
    (asserts! (is-eq tx-sender winner) err-unauthorized)
    (asserts! (get verified challenge) err-invalid-proof)
    (asserts! (not (get active challenge)) err-challenge-active)
    
    (let ((total-pool (get total-pool challenge)))
      (try! (as-contract (stx-transfer? total-pool tx-sender winner)))
      
      (map-set challenges
        { challenge-id: challenge-id }
        (merge challenge { total-pool: u0 })
      )
      
      (ok total-pool)
    )
  )
)

(define-public (refund-challenge (challenge-id uint))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
        (participant-data (unwrap! (map-get? participants { challenge-id: challenge-id, participant: tx-sender }) err-not-found)))
    
    (asserts! (>= stacks-block-height (+ (get end-block challenge) u1000)) err-challenge-active)
    (asserts! (not (get verified challenge)) err-already-verified)
    (asserts! (> (get deposited participant-data) u0) err-insufficient-deposit)
    
    (let ((refund-amount (get deposited participant-data)))
      (try! (as-contract (stx-transfer? refund-amount tx-sender tx-sender)))
      
      (map-set participants
        { challenge-id: challenge-id, participant: tx-sender }
        (merge participant-data { deposited: u0 })
      )
      
      (ok refund-amount)
    )
  )
)

(define-public (cancel-challenge (challenge-id uint))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found)))
    
    (asserts! (is-eq tx-sender (get creator challenge)) err-unauthorized)
    (asserts! (< stacks-block-height (get end-block challenge)) err-challenge-expired)
    (asserts! (is-eq (get participants challenge) u0) err-challenge-active)
    
    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge { active: false })
    )
    
    (ok true)
  )
)

(define-read-only (get-challenge-stats (challenge-id uint))
  (let ((challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found)))
    (ok {
      total-pool: (get total-pool challenge),
      participants: (get participants challenge),
      time-left: (if (> (get end-block challenge) stacks-block-height)
                   (some (- (get end-block challenge) stacks-block-height))
                   none),
      winner: (get winner challenge),
      verified: (get verified challenge)
    })
  )
)
