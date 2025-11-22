;; title: ArchiveMint
;; version: 1.0.0
;; summary: Data storage protocol tracking next-generation memory technology
;; description: Non-volatile storage and advanced persistence architecture through synthetic exposure

;; traits
;;

;; token definitions
(define-non-fungible-token archive-nft uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-storage-type (err u104))
(define-constant err-metadata-frozen (err u105))
(define-constant err-listing-not-found (err u106))
(define-constant err-insufficient-payment (err u107))

;; Storage technology types
(define-constant STORAGE-TYPE-NVME u1)
(define-constant STORAGE-TYPE-OPTANE u2)
(define-constant STORAGE-TYPE-3D-NAND u3)
(define-constant STORAGE-TYPE-MRAM u4)
(define-constant STORAGE-TYPE-RERAM u5)

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var protocol-enabled bool true)
(define-data-var total-storage-capacity uint u0)

;; data maps
(define-map token-metadata
  uint
  {
    storage-type: uint,
    capacity-tb: uint,
    performance-score: uint,
    timestamp: uint,
    metadata-uri: (string-ascii 256),
    frozen: bool
  }
)

(define-map storage-listings
  uint
  {
    price: uint,
    seller: principal
  }
)

(define-map user-holdings
  principal
  uint
)

(define-map storage-type-count
  uint
  uint
)

;; private functions

(define-private (is-valid-storage-type (storage-type uint))
  (or
    (is-eq storage-type STORAGE-TYPE-NVME)
    (or
      (is-eq storage-type STORAGE-TYPE-OPTANE)
      (or
        (is-eq storage-type STORAGE-TYPE-3D-NAND)
        (or
          (is-eq storage-type STORAGE-TYPE-MRAM)
          (is-eq storage-type STORAGE-TYPE-RERAM)
        )
      )
    )
  )
)

(define-private (increment-storage-type-count (storage-type uint))
  (let
    (
      (current-count (default-to u0 (map-get? storage-type-count storage-type)))
    )
    (map-set storage-type-count storage-type (+ current-count u1))
  )
)

(define-private (increment-user-holdings (user principal))
  (let
    (
      (current-holdings (default-to u0 (map-get? user-holdings user)))
    )
    (map-set user-holdings user (+ current-holdings u1))
  )
)

(define-private (decrement-user-holdings (user principal))
  (let
    (
      (current-holdings (default-to u0 (map-get? user-holdings user)))
    )
    (if (> current-holdings u0)
      (map-set user-holdings user (- current-holdings u1))
      false
    )
  )
)

;; public functions

(define-public (mint-archive-nft
  (storage-type uint)
  (capacity-tb uint)
  (performance-score uint)
  (metadata-uri (string-ascii 256))
  )
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    (asserts! (var-get protocol-enabled) err-owner-only)
    (asserts! (is-valid-storage-type storage-type) err-invalid-storage-type)

    (try! (nft-mint? archive-nft token-id tx-sender))

    (map-set token-metadata token-id {
      storage-type: storage-type,
      capacity-tb: capacity-tb,
      performance-score: performance-score,
      timestamp: stacks-block-height,
      metadata-uri: metadata-uri,
      frozen: false
    })

    (var-set last-token-id token-id)
    (var-set total-storage-capacity (+ (var-get total-storage-capacity) capacity-tb))
    (increment-storage-type-count storage-type)
    (increment-user-holdings tx-sender)

    (ok token-id)
  )
)

(define-public (transfer-archive-nft (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (try! (nft-transfer? archive-nft token-id sender recipient))
    (decrement-user-holdings sender)
    (increment-user-holdings recipient)
    (ok true)
  )
)

(define-public (list-for-sale (token-id uint) (price uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? archive-nft token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

    (map-set storage-listings token-id {
      price: price,
      seller: tx-sender
    })

    (ok true)
  )
)

(define-public (cancel-listing (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? storage-listings token-id) err-listing-not-found))
      (token-owner (unwrap! (nft-get-owner? archive-nft token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (map-delete storage-listings token-id)
    (ok true)
  )
)

(define-public (purchase-archive-nft (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? storage-listings token-id) err-listing-not-found))
      (price (get price listing))
      (seller (get seller listing))
    )
    (try! (stx-transfer? price tx-sender seller))
    (try! (nft-transfer? archive-nft token-id seller tx-sender))

    (map-delete storage-listings token-id)
    (decrement-user-holdings seller)
    (increment-user-holdings tx-sender)

    (ok true)
  )
)

(define-public (update-metadata-uri (token-id uint) (new-uri (string-ascii 256)))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? archive-nft token-id) err-token-not-found))
      (metadata (unwrap! (map-get? token-metadata token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (not (get frozen metadata)) err-metadata-frozen)

    (map-set token-metadata token-id
      (merge metadata { metadata-uri: new-uri })
    )

    (ok true)
  )
)

(define-public (freeze-metadata (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? archive-nft token-id) err-token-not-found))
      (metadata (unwrap! (map-get? token-metadata token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

    (map-set token-metadata token-id
      (merge metadata { frozen: true })
    )

    (ok true)
  )
)

(define-public (toggle-protocol (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-enabled enabled)
    (ok true)
  )
)

;; read only functions

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-owner (token-id uint))
  (ok (nft-get-owner? archive-nft token-id))
)

(define-read-only (get-token-metadata (token-id uint))
  (ok (map-get? token-metadata token-id))
)

(define-read-only (get-listing (token-id uint))
  (ok (map-get? storage-listings token-id))
)

(define-read-only (get-user-holdings (user principal))
  (ok (default-to u0 (map-get? user-holdings user)))
)

(define-read-only (get-storage-type-count (storage-type uint))
  (ok (default-to u0 (map-get? storage-type-count storage-type)))
)

(define-read-only (get-total-storage-capacity)
  (ok (var-get total-storage-capacity))
)

(define-read-only (get-protocol-status)
  (ok (var-get protocol-enabled))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (get metadata-uri (unwrap! (map-get? token-metadata token-id) err-token-not-found)))
)
