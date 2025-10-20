(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-funds (err u103))

(define-map music-catalog
  { track-id: uint }
  {
    title: (string-utf8 100),
    artist: principal,
    rights-holder: principal,
    royalty-rate: uint,
    total-plays: uint,
    created-at: uint
  }
)

(define-map usage-tracking
  { track-id: uint, platform: (string-ascii 50) }
  {
    play-count: uint,
    revenue-generated: uint,
    last-updated: uint
  }
)

(define-map licensing-agreements
  { license-id: uint }
  {
    track-id: uint,
    licensee: principal,
    license-type: (string-ascii 30),
    fee: uint,
    start-date: uint,
    end-date: uint,
    active: bool
  }
)

(define-map pending-payments
  { track-id: uint, recipient: principal }
  { amount: uint }
)

(define-data-var next-track-id uint u1)
(define-data-var next-license-id uint u1)

(define-public (register-track (title (string-utf8 100)) (artist principal) (royalty-rate uint))
  (let ((track-id (var-get next-track-id)))
    (begin
      (map-set music-catalog
        { track-id: track-id }
        {
          title: title,
          artist: artist,
          rights-holder: tx-sender,
          royalty-rate: royalty-rate,
          total-plays: u0,
          created-at: stacks-block-height
        }
      )
      (var-set next-track-id (+ track-id u1))
      (ok track-id)
    )
  )
)

(define-public (record-usage (track-id uint) (platform (string-ascii 50)) (play-count uint) (revenue uint))
  (match (map-get? music-catalog { track-id: track-id })
    track (let (
      (current-usage (default-to { play-count: u0, revenue-generated: u0, last-updated: u0 }
                      (map-get? usage-tracking { track-id: track-id, platform: platform })))
      )
      (begin
        (map-set usage-tracking
          { track-id: track-id, platform: platform }
          {
            play-count: (+ (get play-count current-usage) play-count),
            revenue-generated: (+ (get revenue-generated current-usage) revenue),
            last-updated: stacks-block-height
          }
        )
        (map-set music-catalog
          { track-id: track-id }
          (merge track { total-plays: (+ (get total-plays track) play-count) })
        )
        (ok true)
      )
    )
    err-not-found
  )
)

(define-public (create-license (track-id uint) (licensee principal) (license-type (string-ascii 30)) (fee uint) (duration uint))
  (let ((license-id (var-get next-license-id)))
    (if (is-some (map-get? music-catalog { track-id: track-id }))
      (begin
        (map-set licensing-agreements
          { license-id: license-id }
          {
            track-id: track-id,
            licensee: licensee,
            license-type: license-type,
            fee: fee,
            start-date: stacks-block-height,
            end-date: (+ stacks-block-height duration),
            active: true
          }
        )
        (var-set next-license-id (+ license-id u1))
        (ok license-id)
      )
      err-not-found
    )
  )
)

(define-public (distribute-royalties (track-id uint) (amount uint))
  (match (map-get? music-catalog { track-id: track-id })
    track (let (
      (artist-share (/ (* amount (get royalty-rate track)) u100))
      (rights-holder-share (- amount artist-share))
      )
      (begin
        (map-set pending-payments
          { track-id: track-id, recipient: (get artist track) }
          { amount: artist-share }
        )
        (map-set pending-payments
          { track-id: track-id, recipient: (get rights-holder track) }
          { amount: rights-holder-share }
        )
        (ok true)
      )
    )
    err-not-found
  )
)

(define-read-only (get-track-info (track-id uint))
  (map-get? music-catalog { track-id: track-id })
)

(define-read-only (get-usage-stats (track-id uint) (platform (string-ascii 50)))
  (map-get? usage-tracking { track-id: track-id, platform: platform })
)

(define-read-only (get-license-details (license-id uint))
  (map-get? licensing-agreements { license-id: license-id })
)

(define-read-only (get-pending-payment (track-id uint) (recipient principal))
  (map-get? pending-payments { track-id: track-id, recipient: recipient })
)


;; title: royalty-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

