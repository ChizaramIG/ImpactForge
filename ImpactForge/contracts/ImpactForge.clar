;; ImpactForge - A Bitcoin-native contribution and recognition platform on Stacks
;; This contract manages contributor profiles, initiative tracking, and token distribution

(define-constant ECOSYSTEM-STEWARD tx-sender)
(define-constant ERR-FORBIDDEN (err u401))
(define-constant ERR-INSUFFICIENT-IMPACT (err u402))
(define-constant ERR-INVALID-INITIATIVE (err u403))
(define-constant ERR-TOKEN-DISTRIBUTED (err u404))
(define-constant ERR-INITIATIVE-PAUSED (err u405))

;; Data structures
(define-map contributors
  { contributor: principal }
  {
    impact-level: uint,
    contribution-points: uint,
    tokens-earned: uint,
    initiatives-delivered: uint,
    last-contribution: uint
  }
)

(define-map initiatives
  { initiative-id: uint }
  {
    mission: (string-ascii 50),
    token-allocation: uint,
    impact-tier: uint,
    is-live: bool
  }
)

(define-map contributor-initiative-log
  { contributor: principal, initiative-id: uint }
  {
    delivery-status: uint,
    token-issued: bool,
    verification-block: uint
  }
)

(define-data-var initiative-tracker uint u0)
(define-data-var total-tokens-issued uint u0)

;; Initialize a new contributor
(define-public (onboard-contributor)
  (let ((contributor-exists (map-get? contributors { contributor: tx-sender })))
    (if (is-some contributor-exists)
      (err u406) ;; Contributor already onboarded
      (ok (map-set contributors
        { contributor: tx-sender }
        {
          impact-level: u1,
          contribution-points: u0,
          tokens-earned: u0,
          initiatives-delivered: u0,
          last-contribution: u0
        }
      ))
    )
  )
)

;; Create a new initiative (steward only)
(define-public (launch-initiative (mission (string-ascii 50)) (token-allocation uint) (impact-tier uint))
  (if (is-eq tx-sender ECOSYSTEM-STEWARD)
    (let ((new-initiative-id (var-get initiative-tracker)))
      (map-set initiatives
        { initiative-id: new-initiative-id }
        {
          mission: mission,
          token-allocation: token-allocation,
          impact-tier: impact-tier,
          is-live: true
        }
      )
      (var-set initiative-tracker (+ new-initiative-id u1))
      (ok new-initiative-id)
    )
    ERR-FORBIDDEN
  )
)

;; Start working toward initiative
(define-public (commit-to-initiative (initiative-id uint))
  (let ((initiative-details (map-get? initiatives { initiative-id: initiative-id })))
    (if (is-none initiative-details)
      ERR-INVALID-INITIATIVE
      (if (not (get is-live (unwrap! initiative-details ERR-INVALID-INITIATIVE)))
        ERR-INITIATIVE-PAUSED
        (ok (map-set contributor-initiative-log
          { contributor: tx-sender, initiative-id: initiative-id }
          {
            delivery-status: u0,
            token-issued: false,
            verification-block: u0
          }
        ))
      )
    )
  )
)

;; Complete initiative and earn tokens
(define-public (deliver-initiative (initiative-id uint) (quality-score uint))
  (let (
    (initiative-details (map-get? initiatives { initiative-id: initiative-id }))
    (contributor-profile (map-get? contributors { contributor: tx-sender }))
    (initiative-log (map-get? contributor-initiative-log { contributor: tx-sender, initiative-id: initiative-id }))
  )
    (if (is-none initiative-details)
      ERR-INVALID-INITIATIVE
      (if (is-none contributor-profile)
        (err u407) ;; Contributor not onboarded
        (if (is-none initiative-log)
          (err u408) ;; Initiative not committed
          (if (get token-issued (unwrap! initiative-log ERR-INITIATIVE-PAUSED))
            ERR-TOKEN-DISTRIBUTED
            (let (
              (tokens (get token-allocation (unwrap! initiative-details ERR-INVALID-INITIATIVE)))
              (current-contributor (unwrap! contributor-profile (err u407)))
              (new-points (+ (get contribution-points current-contributor) u35))
              (new-tokens (+ (get tokens-earned current-contributor) tokens))
              (new-impact (/ new-points u100))
            )
              (map-set contributor-initiative-log
                { contributor: tx-sender, initiative-id: initiative-id }
                {
                  delivery-status: u100,
                  token-issued: true,
                  verification-block: u1
                }
              )
              (map-set contributors
                { contributor: tx-sender }
                {
                  impact-level: (if (> new-impact (get impact-level current-contributor)) new-impact (get impact-level current-contributor)),
                  contribution-points: new-points,
                  tokens-earned: new-tokens,
                  initiatives-delivered: (+ (get initiatives-delivered current-contributor) u1),
                  last-contribution: u0
                }
              )
              (var-set total-tokens-issued (+ (var-get total-tokens-issued) tokens))
              (ok { tokens: tokens, new-impact: new-impact })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated tokens
(define-public (withdraw-tokens)
  (let ((contributor-profile (map-get? contributors { contributor: tx-sender })))
    (if (is-none contributor-profile)
      (err u407)
      (let ((claimable-tokens (get tokens-earned (unwrap! contributor-profile (err u407)))))
        (if (> claimable-tokens u0)
          (ok {
            withdrawn-tokens: claimable-tokens,
            remaining-tokens: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-contributor-profile (contributor principal))
  (map-get? contributors { contributor: contributor })
)

(define-read-only (get-initiative-details (initiative-id uint))
  (map-get? initiatives { initiative-id: initiative-id })
)

(define-read-only (get-contributor-initiative-log (contributor principal) (initiative-id uint))
  (map-get? contributor-initiative-log { contributor: contributor, initiative-id: initiative-id })
)

(define-read-only (get-total-tokens-issued)
  (var-get total-tokens-issued)
)