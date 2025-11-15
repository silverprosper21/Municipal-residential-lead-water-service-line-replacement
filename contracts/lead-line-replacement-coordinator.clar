;; Lead Line Replacement Coordinator Smart Contract
;; Manages municipal lead water service line replacement programs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-completed (err u104))
(define-constant err-not-lead-line (err u105))
(define-constant err-invalid-priority (err u106))

;; Data Variables
(define-data-var property-id-nonce uint u0)
(define-data-var project-id-nonce uint u0)
(define-data-var test-id-nonce uint u0)
(define-data-var contractor-id-nonce uint u0)
(define-data-var total-properties uint u0)
(define-data-var total-lead-lines uint u0)
(define-data-var total-replaced uint u0)

;; Data Maps

;; Properties
(define-map properties
    { property-id: uint }
    {
        address: (string-ascii 200),
        owner-name: (string-ascii 100),
        property-type: (string-ascii 50),
        has-vulnerable-population: bool,
        registered-at: uint
    }
)

;; Service Lines
(define-map service-lines
    { property-id: uint }
    {
        material: (string-ascii 50),
        installation-year: uint,
        condition: (string-ascii 50),
        replacement-priority: uint,
        marked-for-replacement: bool,
        replacement-status: (string-ascii 50),
        updated-at: uint
    }
)

;; Replacement Projects
(define-map replacement-projects
    { project-id: uint }
    {
        project-name: (string-ascii 200),
        start-date: uint,
        target-completion: uint,
        contractor-id: uint,
        status: (string-ascii 50),
        lines-replaced: uint,
        total-cost: uint,
        funding-source: (string-ascii 100),
        completed-at: uint
    }
)

;; Property to Project Mapping
(define-map property-projects
    { property-id: uint, project-id: uint }
    { linked-at: uint }
)

;; Lead Test Results
(define-map lead-tests
    { test-id: uint }
    {
        property-id: uint,
        sample-date: uint,
        lead-concentration: uint,
        exceeds-action-level: bool,
        post-replacement: bool,
        lab-reference: (string-ascii 100)
    }
)

;; Contractors
(define-map contractors
    { contractor-id: uint }
    {
        company-name: (string-ascii 200),
        license-number: (string-ascii 100),
        certified: bool,
        active: bool,
        projects-completed: uint,
        registered-at: uint
    }
)

;; Authorized Personnel
(define-map authorized-staff
    { staff: principal }
    {
        role: (string-ascii 50),
        authorized: bool,
        authorized-at: uint
    }
)

;; Project History Tracking
(define-map property-project-history
    { property-id: uint }
    { project-ids: (list 10 uint) }
)

;; Contractor Project History
(define-map contractor-projects-history
    { contractor-id: uint }
    { project-ids: (list 100 uint) }
)

;; Read-Only Functions

;; Get property details
(define-read-only (get-property (property-id uint))
    (map-get? properties { property-id: property-id })
)

;; Get service line details
(define-read-only (get-service-line (property-id uint))
    (map-get? service-lines { property-id: property-id })
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? replacement-projects { project-id: project-id })
)

;; Get lead test result
(define-read-only (get-lead-test (test-id uint))
    (map-get? lead-tests { test-id: test-id })
)

;; Get contractor details
(define-read-only (get-contractor (contractor-id uint))
    (map-get? contractors { contractor-id: contractor-id })
)

;; Check if staff is authorized
(define-read-only (is-authorized (staff principal))
    (match (map-get? authorized-staff { staff: staff })
        record (get authorized record)
        false
    )
)

;; Get property project history
(define-read-only (get-property-history (property-id uint))
    (map-get? property-project-history { property-id: property-id })
)

;; Get contractor project history
(define-read-only (get-contractor-projects (contractor-id uint))
    (map-get? contractor-projects-history { contractor-id: contractor-id })
)

;; Get system statistics
(define-read-only (get-system-stats)
    {
        total-properties: (var-get total-properties),
        total-lead-lines: (var-get total-lead-lines),
        total-replaced: (var-get total-replaced),
        replacement-rate: (if (> (var-get total-lead-lines) u0)
            (/ (* (var-get total-replaced) u100) (var-get total-lead-lines))
            u0
        )
    }
)

;; Check if property is linked to project
(define-read-only (is-property-in-project (property-id uint) (project-id uint))
    (is-some (map-get? property-projects { property-id: property-id, project-id: project-id }))
)

;; Public Functions

;; Register a property
(define-public (register-property
    (address (string-ascii 200))
    (owner-name (string-ascii 100))
    (property-type (string-ascii 50))
    (has-vulnerable-population bool))
    (let
        (
            (new-property-id (+ (var-get property-id-nonce) u1))
        )
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (map-set properties
            { property-id: new-property-id }
            {
                address: address,
                owner-name: owner-name,
                property-type: property-type,
                has-vulnerable-population: has-vulnerable-population,
                registered-at: block-height
            }
        )
        
        ;; Initialize project history
        (map-set property-project-history
            { property-id: new-property-id }
            { project-ids: (list) }
        )
        
        (var-set property-id-nonce new-property-id)
        (var-set total-properties (+ (var-get total-properties) u1))
        
        (ok new-property-id)
    )
)

;; Register service line
(define-public (register-service-line
    (property-id uint)
    (material (string-ascii 50))
    (installation-year uint)
    (condition (string-ascii 50))
    (replacement-priority uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? properties { property-id: property-id })) err-not-found)
        
        (map-set service-lines
            { property-id: property-id }
            {
                material: material,
                installation-year: installation-year,
                condition: condition,
                replacement-priority: replacement-priority,
                marked-for-replacement: (is-eq material "lead"),
                replacement-status: "identified",
                updated-at: block-height
            }
        )
        
        ;; Increment lead line count if material is lead
        (if (is-eq material "lead")
            (var-set total-lead-lines (+ (var-get total-lead-lines) u1))
            true
        )
        
        (ok true)
    )
)

;; Update service line material (after verification)
(define-public (update-service-line-material
    (property-id uint)
    (material (string-ascii 50)))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (match (map-get? service-lines { property-id: property-id })
            line
                (let
                    (
                        (old-material (get material line))
                        (was-lead (is-eq old-material "lead"))
                        (is-lead (is-eq material "lead"))
                    )
                    (map-set service-lines
                        { property-id: property-id }
                        (merge line {
                            material: material,
                            marked-for-replacement: is-lead,
                            updated-at: block-height
                        })
                    )
                    
                    ;; Update lead line count
                    (if (and was-lead (not is-lead))
                        (var-set total-lead-lines (- (var-get total-lead-lines) u1))
                        (if (and (not was-lead) is-lead)
                            (var-set total-lead-lines (+ (var-get total-lead-lines) u1))
                            true
                        )
                    )
                    
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Create replacement project
(define-public (create-replacement-project
    (project-name (string-ascii 200))
    (target-completion uint)
    (total-cost uint)
    (funding-source (string-ascii 100)))
    (let
        (
            (new-project-id (+ (var-get project-id-nonce) u1))
        )
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (map-set replacement-projects
            { project-id: new-project-id }
            {
                project-name: project-name,
                start-date: block-height,
                target-completion: target-completion,
                contractor-id: u0,
                status: "planned",
                lines-replaced: u0,
                total-cost: total-cost,
                funding-source: funding-source,
                completed-at: u0
            }
        )
        
        (var-set project-id-nonce new-project-id)
        
        (ok new-project-id)
    )
)

;; Assign contractor to project
(define-public (assign-contractor (project-id uint) (contractor-id uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? contractors { contractor-id: contractor-id })) err-not-found)
        
        (match (map-get? replacement-projects { project-id: project-id })
            project
                (begin
                    (map-set replacement-projects
                        { project-id: project-id }
                        (merge project { contractor-id: contractor-id, status: "assigned" })
                    )
                    
                    ;; Update contractor project history
                    (match (map-get? contractor-projects-history { contractor-id: contractor-id })
                        history
                            (map-set contractor-projects-history
                                { contractor-id: contractor-id }
                                { project-ids: (unwrap-panic (as-max-len? (append (get project-ids history) project-id) u100)) }
                            )
                        (map-set contractor-projects-history
                            { contractor-id: contractor-id }
                            { project-ids: (list project-id) }
                        )
                    )
                    
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Link property to project
(define-public (link-property-to-project (property-id uint) (project-id uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? properties { property-id: property-id })) err-not-found)
        (asserts! (is-some (map-get? replacement-projects { project-id: project-id })) err-not-found)
        
        (map-set property-projects
            { property-id: property-id, project-id: project-id }
            { linked-at: block-height }
        )
        
        ;; Update property history
        (match (map-get? property-project-history { property-id: property-id })
            history
                (map-set property-project-history
                    { property-id: property-id }
                    { project-ids: (unwrap-panic (as-max-len? (append (get project-ids history) project-id) u10)) }
                )
            (map-set property-project-history
                { property-id: property-id }
                { project-ids: (list project-id) }
            )
        )
        
        (ok true)
    )
)

;; Update project status
(define-public (update-project-status (project-id uint) (status (string-ascii 50)))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (match (map-get? replacement-projects { project-id: project-id })
            project
                (begin
                    (map-set replacement-projects
                        { project-id: project-id }
                        (merge project { status: status })
                    )
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Complete project
(define-public (complete-project (project-id uint) (lines-replaced uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (match (map-get? replacement-projects { project-id: project-id })
            project
                (begin
                    (asserts! (not (is-eq (get status project) "completed")) err-already-completed)
                    
                    (map-set replacement-projects
                        { project-id: project-id }
                        (merge project {
                            status: "completed",
                            lines-replaced: lines-replaced,
                            completed-at: block-height
                        })
                    )
                    
                    ;; Update total replaced count
                    (var-set total-replaced (+ (var-get total-replaced) lines-replaced))
                    
                    ;; Update contractor completed projects
                    (match (map-get? contractors { contractor-id: (get contractor-id project) })
                        contractor
                            (map-set contractors
                                { contractor-id: (get contractor-id project) }
                                (merge contractor { projects-completed: (+ (get projects-completed contractor) u1) })
                            )
                        true
                    )
                    
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Record lead test
(define-public (record-lead-test
    (property-id uint)
    (lead-concentration uint)
    (exceeds-action-level bool)
    (post-replacement bool)
    (lab-reference (string-ascii 100)))
    (let
        (
            (new-test-id (+ (var-get test-id-nonce) u1))
        )
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? properties { property-id: property-id })) err-not-found)
        
        (map-set lead-tests
            { test-id: new-test-id }
            {
                property-id: property-id,
                sample-date: block-height,
                lead-concentration: lead-concentration,
                exceeds-action-level: exceeds-action-level,
                post-replacement: post-replacement,
                lab-reference: lab-reference
            }
        )
        
        (var-set test-id-nonce new-test-id)
        
        (ok new-test-id)
    )
)

;; Register contractor
(define-public (register-contractor
    (company-name (string-ascii 200))
    (license-number (string-ascii 100))
    (certified bool))
    (let
        (
            (new-contractor-id (+ (var-get contractor-id-nonce) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set contractors
            { contractor-id: new-contractor-id }
            {
                company-name: company-name,
                license-number: license-number,
                certified: certified,
                active: true,
                projects-completed: u0,
                registered-at: block-height
            }
        )
        
        ;; Initialize project history
        (map-set contractor-projects-history
            { contractor-id: new-contractor-id }
            { project-ids: (list) }
        )
        
        (var-set contractor-id-nonce new-contractor-id)
        
        (ok new-contractor-id)
    )
)

;; Update contractor status
(define-public (update-contractor-status (contractor-id uint) (active bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (match (map-get? contractors { contractor-id: contractor-id })
            contractor
                (begin
                    (map-set contractors
                        { contractor-id: contractor-id }
                        (merge contractor { active: active })
                    )
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Authorize staff
(define-public (authorize-staff (staff principal) (role (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set authorized-staff
            { staff: staff }
            {
                role: role,
                authorized: true,
                authorized-at: block-height
            }
        )
        
        (ok true)
    )
)

;; Revoke authorization
(define-public (revoke-authorization (staff principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (match (map-get? authorized-staff { staff: staff })
            personnel
                (begin
                    (map-set authorized-staff
                        { staff: staff }
                        (merge personnel { authorized: false })
                    )
                    (ok true)
                )
            err-not-found
        )
    )
)

;; Update property priority
(define-public (update-property-priority (property-id uint) (new-priority uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        (match (map-get? service-lines { property-id: property-id })
            line
                (begin
                    (map-set service-lines
                        { property-id: property-id }
                        (merge line {
                            replacement-priority: new-priority,
                            updated-at: block-height
                        })
                    )
                    (ok true)
                )
            err-not-found
        )
    )
)

