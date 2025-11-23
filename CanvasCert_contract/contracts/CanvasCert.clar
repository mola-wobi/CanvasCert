;; title: CanvasCert
;; version: 1.0.0
;; summary: NFT certificates of authenticity for physical artwork
;; description: Issues non-fungible tokens as on-chain certificates of authenticity
;;              and detailed provenance for physical artwork

;; traits
;; This contract implements SIP-009 NFT standard functions
;; To use with an external trait, deploy the trait separately and use:
;; (impl-trait .nft-trait.nft-trait)

;; token definitions
(define-non-fungible-token canvas-cert uint)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-NOT-TOKEN-OWNER (err u103))
(define-constant ERR-INVALID-INPUT (err u104))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Stores artwork metadata
(define-map artwork-metadata uint {
    title: (string-ascii 100),
    artist: (string-ascii 100),
    creation-year: uint,
    medium: (string-ascii 100),
    dimensions: (string-ascii 50),
    image-hash: (buff 32),
    certificate-uri: (string-ascii 256)
})

;; Stores provenance history entries
(define-map provenance-entries uint (list 20 {
    owner: principal,
    timestamp: uint,
    notes: (string-ascii 200)
}))

;; Stores authorized minters
(define-map authorized-minters principal bool)

;; public functions

;; Mint a new certificate NFT
(define-public (mint-certificate
    (recipient principal)
    (title (string-ascii 100))
    (artist (string-ascii 100))
    (creation-year uint)
    (medium (string-ascii 100))
    (dimensions (string-ascii 50))
    (image-hash (buff 32))
    (certificate-uri (string-ascii 256)))
    (let
        ((new-id (+ (var-get last-token-id) u1)))
        ;; Check authorization
        (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                     (default-to false (map-get? authorized-minters tx-sender)))
                  ERR-NOT-AUTHORIZED)
        ;; Mint the NFT
        (try! (nft-mint? canvas-cert new-id recipient))
        ;; Store metadata
        (map-set artwork-metadata new-id {
            title: title,
            artist: artist,
            creation-year: creation-year,
            medium: medium,
            dimensions: dimensions,
            image-hash: image-hash,
            certificate-uri: certificate-uri
        })
        ;; Initialize provenance with first entry
        (map-set provenance-entries new-id (list {
            owner: recipient,
            timestamp: stacks-block-height,
            notes: "Certificate issued"
        }))
        ;; Update token counter
        (var-set last-token-id new-id)
        (ok new-id)
    )
)

;; Transfer certificate to new owner
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        ;; Verify sender owns the token
        (asserts! (is-eq (some sender) (nft-get-owner? canvas-cert token-id)) ERR-NOT-TOKEN-OWNER)
        ;; Verify tx-sender is authorized
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
        ;; Perform transfer
        (try! (nft-transfer? canvas-cert token-id sender recipient))
        ;; Update provenance
        (add-provenance-entry token-id recipient "Ownership transferred")
        (ok true)
    )
)

;; Add provenance entry (only token owner can add notes)
(define-public (add-provenance-note (token-id uint) (notes (string-ascii 200)))
    (let
        ((owner (unwrap! (nft-get-owner? canvas-cert token-id) ERR-NOT-FOUND)))
        ;; Verify caller is token owner
        (asserts! (is-eq tx-sender owner) ERR-NOT-TOKEN-OWNER)
        ;; Add provenance entry
        (add-provenance-entry token-id owner notes)
        (ok true)
    )
)

;; Add or remove authorized minter (only contract owner)
(define-public (set-minter (minter principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set authorized-minters minter authorized))
    )
)

;; read only functions

;; Get token URI (for NFT trait compliance)
(define-read-only (get-token-uri (token-id uint))
    (ok (some (get certificate-uri (unwrap! (map-get? artwork-metadata token-id) (err u101)))))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? canvas-cert token-id))
)

;; Get last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get artwork metadata
(define-read-only (get-artwork-metadata (token-id uint))
    (ok (map-get? artwork-metadata token-id))
)

;; Get provenance history
(define-read-only (get-provenance (token-id uint))
    (ok (map-get? provenance-entries token-id))
)

;; Check if address is authorized minter
(define-read-only (is-authorized-minter (address principal))
    (ok (default-to false (map-get? authorized-minters address)))
)

;; Verify certificate authenticity by checking image hash
(define-read-only (verify-certificate (token-id uint) (provided-hash (buff 32)))
    (let
        ((metadata (unwrap! (map-get? artwork-metadata token-id) ERR-NOT-FOUND)))
        (ok (is-eq (get image-hash metadata) provided-hash))
    )
)

;; private functions

;; Helper to add provenance entry
(define-private (add-provenance-entry (token-id uint) (owner principal) (notes (string-ascii 200)))
    (let
        ((current-provenance (default-to (list) (map-get? provenance-entries token-id)))
         (new-entry {
            owner: owner,
            timestamp: stacks-block-height,
            notes: notes
         }))
        (map-set provenance-entries token-id
            (unwrap-panic (as-max-len? (append current-provenance new-entry) u20)))
    )
)
