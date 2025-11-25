;; title: ConsultFlow
;; version: 1.0.0
;; summary: Tokenized registry for consulting frameworks and advisory method IP protection
;; description: This contract enables consultants to register, protect, and monetize their
;; consulting frameworks and advisory methodologies as tokenized intellectual property.

;; traits
;;

;; token definitions
;; SIP-009 compliant NFT for consulting frameworks
(define-non-fungible-token consulting-framework uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-registered (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-payment-failed (err u105))
(define-constant err-not-for-sale (err u106))
(define-constant err-already-licensed (err u107))

;; data vars
(define-data-var framework-nonce uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points

;; data maps
;; Framework registry mapping framework ID to metadata
(define-map framework-registry
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    registration-block: uint,
    license-price: uint,
    is-for-sale: bool
  }
)

;; Framework content hash (IPFS or similar)
(define-map framework-content uint (string-ascii 64))

;; Licensing records - who has licensed which framework
(define-map framework-licenses
  {framework-id: uint, licensee: principal}
  {
    licensed-at: uint,
    price-paid: uint,
    license-type: (string-ascii 20)
  }
)

;; Framework endorsements/ratings
(define-map framework-endorsements
  {framework-id: uint, endorser: principal}
  {
    rating: uint,
    comment: (string-utf8 200),
    endorsed-at: uint
  }
)

;; Revenue tracking per framework
(define-map framework-revenue uint uint)

;; public functions

;; Register a new consulting framework or advisory method
(define-public (register-framework
    (title (string-ascii 100))
    (description (string-utf8 500))
    (category (string-ascii 50))
    (content-hash (string-ascii 64))
    (license-price uint)
    (for-sale bool))
  (let
    (
      (framework-id (+ (var-get framework-nonce) u1))
    )
    ;; Mint NFT to the creator
    (try! (nft-mint? consulting-framework framework-id tx-sender))

    ;; Register framework metadata
    (map-set framework-registry framework-id {
      creator: tx-sender,
      title: title,
      description: description,
      category: category,
      registration-block: stacks-block-height,
      license-price: license-price,
      is-for-sale: for-sale
    })

    ;; Store content hash
    (map-set framework-content framework-id content-hash)

    ;; Initialize revenue tracking
    (map-set framework-revenue framework-id u0)

    ;; Increment nonce
    (var-set framework-nonce framework-id)

    (ok framework-id)
  )
)

;; Purchase a license to use a consulting framework
(define-public (purchase-license (framework-id uint) (license-type (string-ascii 20)))
  (let
    (
      (framework (unwrap! (map-get? framework-registry framework-id) err-not-found))
      (license-price (get license-price framework))
      (creator (get creator framework))
      (platform-fee (/ (* license-price (var-get platform-fee-percentage)) u10000))
      (creator-payment (- license-price platform-fee))
    )
    ;; Check if framework is for sale
    (asserts! (get is-for-sale framework) err-not-for-sale)

    ;; Check if already licensed
    (asserts! (is-none (map-get? framework-licenses {framework-id: framework-id, licensee: tx-sender}))
              err-already-licensed)

    ;; Check valid price
    (asserts! (> license-price u0) err-invalid-price)

    ;; Transfer payment to creator
    (try! (stx-transfer? creator-payment tx-sender creator))

    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? platform-fee tx-sender contract-owner))

    ;; Record the license
    (map-set framework-licenses
      {framework-id: framework-id, licensee: tx-sender}
      {
        licensed-at: stacks-block-height,
        price-paid: license-price,
        license-type: license-type
      }
    )

    ;; Update revenue tracking
    (map-set framework-revenue framework-id
      (+ (default-to u0 (map-get? framework-revenue framework-id)) license-price))

    (ok true)
  )
)

;; Update framework pricing and availability
(define-public (update-framework-pricing (framework-id uint) (new-price uint) (for-sale bool))
  (let
    (
      (framework (unwrap! (map-get? framework-registry framework-id) err-not-found))
    )
    ;; Only creator can update
    (asserts! (is-eq tx-sender (get creator framework)) err-unauthorized)

    ;; Update the framework
    (map-set framework-registry framework-id
      (merge framework {license-price: new-price, is-for-sale: for-sale}))

    (ok true)
  )
)

;; Endorse/rate a framework
(define-public (endorse-framework
    (framework-id uint)
    (rating uint)
    (comment (string-utf8 200)))
  (begin
    ;; Check framework exists
    (asserts! (is-some (map-get? framework-registry framework-id)) err-not-found)

    ;; Rating must be between 1-5
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-price)

    ;; Record endorsement
    (map-set framework-endorsements
      {framework-id: framework-id, endorser: tx-sender}
      {
        rating: rating,
        comment: comment,
        endorsed-at: stacks-block-height
      }
    )

    (ok true)
  )
)

;; Transfer framework ownership (NFT transfer)
(define-public (transfer-framework (framework-id uint) (recipient principal))
  (let
    (
      (framework (unwrap! (map-get? framework-registry framework-id) err-not-found))
    )
    ;; Verify sender owns the NFT
    (asserts! (is-eq tx-sender (unwrap! (nft-get-owner? consulting-framework framework-id) err-not-found))
              err-unauthorized)

    ;; Transfer NFT
    (try! (nft-transfer? consulting-framework framework-id tx-sender recipient))

    ;; Update creator in registry
    (map-set framework-registry framework-id
      (merge framework {creator: recipient}))

    (ok true)
  )
)

;; Update platform fee (owner only)
(define-public (update-platform-fee (new-fee-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee-percentage u1000) err-invalid-price) ;; Max 10%
    (var-set platform-fee-percentage new-fee-percentage)
    (ok true)
  )
)

;; read only functions

;; Get framework details
(define-read-only (get-framework (framework-id uint))
  (ok (map-get? framework-registry framework-id))
)

;; Get framework content hash
(define-read-only (get-framework-content (framework-id uint))
  (ok (map-get? framework-content framework-id))
)

;; Check if user has license
(define-read-only (has-license (framework-id uint) (user principal))
  (ok (is-some (map-get? framework-licenses {framework-id: framework-id, licensee: user})))
)

;; Get license details
(define-read-only (get-license-details (framework-id uint) (licensee principal))
  (ok (map-get? framework-licenses {framework-id: framework-id, licensee: licensee}))
)

;; Get endorsement
(define-read-only (get-endorsement (framework-id uint) (endorser principal))
  (ok (map-get? framework-endorsements {framework-id: framework-id, endorser: endorser}))
)

;; Get total revenue for a framework
(define-read-only (get-framework-revenue (framework-id uint))
  (ok (default-to u0 (map-get? framework-revenue framework-id)))
)

;; Get current framework count
(define-read-only (get-framework-count)
  (ok (var-get framework-nonce))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

;; Get framework owner
(define-read-only (get-framework-owner (framework-id uint))
  (ok (nft-get-owner? consulting-framework framework-id))
)

;; private functions
;;
