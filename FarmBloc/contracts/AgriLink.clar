;; AgroChain: Decentralized Agricultural Supply Chain & Food Safety Platform
;; A blockchain-based infrastructure enabling real-time crop quality tracking,
;; verification, and food safety compliance through IoT sensors, certified inspectors,
;; and distributed governance protocols for agricultural transparency

;; Primary contract ownership and governance management
(define-data-var contract-owner-address principal tx-sender)
(define-data-var authorized-platform-coordinators (list 10 principal) (list))

;; Crop quality inspection records with comprehensive parameter tracking
(define-map crop-quality-inspection-records
  {
    farm-location-identifier: uint,
    inspection-timestamp: uint
  }
  {
    soil-acidity-level-ph: uint,                   ;; pH multiplied by 100 for precision (650 = pH 6.5)
    nutrient-nitrogen-concentration-ppm: uint,     ;; Nitrogen in parts per million * 100
    soil-moisture-percentage: uint,                ;; Soil moisture content * 100
    ambient-temperature-celsius: uint,             ;; Temperature in Celsius * 100
    soil-salinity-microsiemens: uint,             ;; Electrical conductivity in microsiemens/cm
    organic-matter-content-percentage: uint,       ;; Organic matter percentage * 100
    inspection-verification-status: bool,
    inspector-principal: (optional principal)
  }
)

;; Authorized IoT farm sensor operators and data collection providers registry
(define-map certified-farm-sensor-operators principal bool)

;; Accredited agricultural inspection agency registry with operational details
(define-map agricultural-inspection-agency-registry
  uint
  {
    agency-official-designation: (string-ascii 50),
    agency-headquarters-location: (string-ascii 100),
    agency-active-accreditation-status: bool
  }
)

;; Geographic farm monitoring locations with detailed site information
(define-map farm-monitoring-location-registry
  uint
  {
    farm-descriptive-designation: (string-ascii 50),
    latitude-position-precise: int,                ;; Latitude * 1,000,000 for precision
    longitude-position-precise: int,               ;; Longitude * 1,000,000 for precision
    crop-type-classification: (string-ascii 20),
    farm-operational-status: bool
  }
)

;; Auto-incrementing unique identifier counters
(define-data-var next-farm-location-id uint u1)
(define-data-var next-agency-registration-id uint u1)

;; System error constants with standardized naming
(define-constant ERR-UNAUTHORIZED-ACCESS u1)
(define-constant ERR-INVALID-DATA-FORMAT u2)
(define-constant ERR-RECORD-NOT-FOUND u3)
(define-constant ERR-ALREADY-VERIFIED u4)
(define-constant ERR-VALUE-OUT-OF-RANGE u5)
(define-constant ERR-INVALID-PARAMETERS u6)
(define-constant ERR-DUPLICATE-RECORD u7)
(define-constant ERR-CAPACITY-EXCEEDED u8)

;; Agricultural safety standards and regulatory thresholds
(define-constant optimal-ph-level-minimum u550)                  ;; pH 5.5 minimum for most crops
(define-constant optimal-ph-level-maximum u750)                  ;; pH 7.5 maximum for most crops
(define-constant minimum-nitrogen-concentration-required u2000)  ;; 20 ppm minimum nitrogen
(define-constant maximum-moisture-safe-level u8000)              ;; 80% maximum moisture content
(define-constant maximum-temperature-optimal-level u3500)        ;; 35 degrees Celsius maximum temperature

;; Geographic coordinate system boundaries for validation
(define-constant latitude-maximum-boundary 90000000)             ;; 90.000000 degrees North maximum latitude
(define-constant latitude-minimum-boundary -90000000)            ;; 90.000000 degrees South minimum latitude
(define-constant longitude-maximum-boundary 180000000)           ;; 180.000000 degrees East maximum longitude
(define-constant longitude-minimum-boundary -180000000)          ;; 180.000000 degrees West minimum longitude

;; System operational constraints and limits
(define-constant maximum-timestamp-value-allowed u281474976710655)   ;; Maximum uint64 timestamp value
(define-constant maximum-coordinator-capacity u10)                   ;; Maximum platform coordinators
(define-constant maximum-ph-measurement-value u1400)                 ;; pH 14.00 absolute maximum value
(define-constant maximum-temperature-measurement u10000)             ;; 100 degrees Celsius absolute maximum temperature

;; Input validation helper functions for data integrity
(define-private (validate-text-input-not-empty (text-input (string-ascii 100)))
  (> (len text-input) u0)
)

;; Crop type classification validation
(define-private (validate-crop-type-classification (crop-type (string-ascii 20)))
  (or 
    (is-eq crop-type "wheat")
    (is-eq crop-type "corn")
    (is-eq crop-type "rice")
    (is-eq crop-type "soybean")
    (is-eq crop-type "cotton")
    (is-eq crop-type "vegetables")
    (is-eq crop-type "fruits")
    (is-eq crop-type "barley")
    (is-eq crop-type "sugarcane")
    (is-eq crop-type "coffee")
  )
)

;; Geographic coordinate validation within Earth's boundaries
(define-private (validate-coordinate-boundaries (latitude-value int) (longitude-value int))
  (and 
    (>= latitude-value latitude-minimum-boundary)
    (<= latitude-value latitude-maximum-boundary)
    (>= longitude-value longitude-minimum-boundary)
    (<= longitude-value longitude-maximum-boundary)
  )
)

;; Farm location existence verification
(define-private (verify-farm-location-exists (location-id uint))
  (and 
    (> location-id u0)
    (< location-id (var-get next-farm-location-id))
    (is-some (map-get? farm-monitoring-location-registry location-id))
  )
)

;; Timestamp format validation for data collection
(define-private (validate-timestamp-within-bounds (timestamp-value uint))
  (and 
    (> timestamp-value u0)
    (<= timestamp-value maximum-timestamp-value-allowed)
  )
)

;; Comprehensive crop quality parameter validation
(define-private (validate-crop-quality-parameters
                 (ph-measurement uint) (nitrogen-measurement uint) (moisture-measurement uint) 
                 (temperature-measurement uint) (salinity-measurement uint) (organic-matter-measurement uint))
  (and
    (and (>= ph-measurement u0) (<= ph-measurement maximum-ph-measurement-value))
    (>= nitrogen-measurement u0)
    (>= moisture-measurement u0)
    (and (>= temperature-measurement u0) (<= temperature-measurement maximum-temperature-measurement))
    (>= salinity-measurement u0)
    (>= organic-matter-measurement u0)
  )
)

;; Administrative privilege verification functions
(define-read-only (check-user-coordinator-status (user-address principal))
  (is-some (index-of (var-get authorized-platform-coordinators) user-address))
)

(define-read-only (check-contract-owner-status (user-address principal))
  (is-eq user-address (var-get contract-owner-address))
)

(define-read-only (verify-administrative-access-rights (user-address principal))
  (or (check-contract-owner-status user-address) (check-user-coordinator-status user-address))
)

(define-read-only (verify-sensor-operator-certification (operator-address principal))
  (default-to false (map-get? certified-farm-sensor-operators operator-address))
)

;; Platform initialization and setup
(define-public (initialize-agricultural-tracking-platform)
  (begin
    (asserts! (check-contract-owner-status tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (ok true)
  )
)

;; Coordinator management and privilege control
(define-public (add-platform-coordinator (new-coordinator-address principal))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (is-none (index-of (var-get authorized-platform-coordinators) new-coordinator-address)) 
              (err ERR-DUPLICATE-RECORD))
    
    (let ((current-coordinator-list (var-get authorized-platform-coordinators)))
      (asserts! (< (len current-coordinator-list) maximum-coordinator-capacity) 
                (err ERR-CAPACITY-EXCEEDED))
      
      (let ((updated-coordinator-list 
              (unwrap! (as-max-len? (concat current-coordinator-list (list new-coordinator-address)) u10) 
                      (err ERR-CAPACITY-EXCEEDED))))
        (var-set authorized-platform-coordinators updated-coordinator-list)
        (ok true)
      )
    )
  )
)

(define-public (remove-platform-coordinator (coordinator-address-to-remove principal))
  (begin
    (asserts! (check-contract-owner-status tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (is-some (index-of (var-get authorized-platform-coordinators) coordinator-address-to-remove)) 
              (err ERR-RECORD-NOT-FOUND))
    
    (let ((current-coordinator-list (var-get authorized-platform-coordinators))
          (coordinator-list-position (unwrap! (index-of current-coordinator-list coordinator-address-to-remove)
                                       (err ERR-RECORD-NOT-FOUND))))
      (if (is-eq coordinator-list-position u0)
        (if (is-eq (len current-coordinator-list) u1)
          (var-set authorized-platform-coordinators (list))
          (var-set authorized-platform-coordinators 
                   (unwrap! (slice? current-coordinator-list u1 (len current-coordinator-list))
                           (err ERR-RECORD-NOT-FOUND))))
        (let ((coordinators-before-target (unwrap! (slice? current-coordinator-list u0 coordinator-list-position) 
                                                    (err ERR-RECORD-NOT-FOUND)))
              (coordinators-after-target (if (< (+ coordinator-list-position u1) (len current-coordinator-list))
                                             (unwrap! (slice? current-coordinator-list (+ coordinator-list-position u1) (len current-coordinator-list))
                                                     (err ERR-RECORD-NOT-FOUND))
                                             (list))))
          (var-set authorized-platform-coordinators 
                   (unwrap! (as-max-len? (concat coordinators-before-target coordinators-after-target) u10)
                           (err ERR-CAPACITY-EXCEEDED)))
        )
      )
      (ok true)
    )
  )
)

;; Sensor operator certification management
(define-public (authorize-farm-sensor-operator (operator-address principal))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (not (verify-sensor-operator-certification operator-address)) (err ERR-DUPLICATE-RECORD))
    
    (map-set certified-farm-sensor-operators operator-address true)
    (ok true)
  )
)

(define-public (revoke-sensor-operator-authorization (operator-address principal))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (verify-sensor-operator-certification operator-address) (err ERR-RECORD-NOT-FOUND))
    
    (map-set certified-farm-sensor-operators operator-address false)
    (ok true)
  )
)

;; Agricultural inspection agency registration and management
(define-public (register-agricultural-inspection-agency 
                (agency-name (string-ascii 50)) 
                (agency-address (string-ascii 100)))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (validate-text-input-not-empty agency-name) (err ERR-INVALID-PARAMETERS))
    (asserts! (validate-text-input-not-empty agency-address) (err ERR-INVALID-PARAMETERS))
    
    (let ((new-agency-identifier (var-get next-agency-registration-id)))
      (map-set agricultural-inspection-agency-registry 
               new-agency-identifier 
               {
                 agency-official-designation: agency-name,
                 agency-headquarters-location: agency-address,
                 agency-active-accreditation-status: true
               })
      (var-set next-agency-registration-id (+ new-agency-identifier u1))
      (ok new-agency-identifier)
    )
  )
)

(define-public (deactivate-agricultural-inspection-agency (agency-identifier uint))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    
    (let ((agency-record (map-get? agricultural-inspection-agency-registry agency-identifier)))
      (asserts! (is-some agency-record) (err ERR-RECORD-NOT-FOUND))
      
      (map-set agricultural-inspection-agency-registry 
               agency-identifier 
               (merge (unwrap! agency-record (err ERR-RECORD-NOT-FOUND))
                      { agency-active-accreditation-status: false }))
      (ok true)
    )
  )
)

;; Farm monitoring location establishment and management
(define-public (create-farm-monitoring-location 
                (farm-name (string-ascii 50)) 
                (latitude-coordinate int) 
                (longitude-coordinate int) 
                (crop-classification (string-ascii 20)))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (validate-text-input-not-empty farm-name) (err ERR-INVALID-PARAMETERS))
    (asserts! (validate-coordinate-boundaries latitude-coordinate longitude-coordinate) (err ERR-VALUE-OUT-OF-RANGE))
    (asserts! (validate-crop-type-classification crop-classification) (err ERR-INVALID-PARAMETERS))
    
    (let ((new-location-identifier (var-get next-farm-location-id)))
      (map-set farm-monitoring-location-registry 
               new-location-identifier 
               {
                 farm-descriptive-designation: farm-name,
                 latitude-position-precise: latitude-coordinate,
                 longitude-position-precise: longitude-coordinate,
                 crop-type-classification: crop-classification,
                 farm-operational-status: true
               })
      (var-set next-farm-location-id (+ new-location-identifier u1))
      (ok new-location-identifier)
    )
  )
)

(define-public (disable-farm-monitoring-location (location-identifier uint))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    
    (let ((location-record (map-get? farm-monitoring-location-registry location-identifier)))
      (asserts! (is-some location-record) (err ERR-RECORD-NOT-FOUND))
      
      (map-set farm-monitoring-location-registry 
               location-identifier 
               (merge (unwrap! location-record (err ERR-RECORD-NOT-FOUND))
                      { farm-operational-status: false }))
      (ok true)
    )
  )
)

;; Crop quality data collection and inspection storage
(define-public (submit-crop-quality-inspection-data
                (farm-location-id uint)
                (inspection-timestamp uint)
                (ph-level-value uint)
                (nitrogen-level uint)
                (moisture-level uint)
                (temperature-reading uint)
                (salinity-reading uint)
                (organic-matter-reading uint))
  (begin
    (asserts! (verify-sensor-operator-certification tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (verify-farm-location-exists farm-location-id) (err ERR-RECORD-NOT-FOUND))
    (asserts! (validate-timestamp-within-bounds inspection-timestamp) (err ERR-INVALID-DATA-FORMAT))
    (asserts! (validate-crop-quality-parameters 
               ph-level-value nitrogen-level moisture-level 
               temperature-reading salinity-reading organic-matter-reading) 
              (err ERR-INVALID-DATA-FORMAT))
    
    (let ((inspection-key { farm-location-identifier: farm-location-id, inspection-timestamp: inspection-timestamp }))
      (asserts! (is-none (map-get? crop-quality-inspection-records inspection-key))
                (err ERR-DUPLICATE-RECORD))
      
      (map-set crop-quality-inspection-records
               inspection-key
               {
                 soil-acidity-level-ph: ph-level-value,
                 nutrient-nitrogen-concentration-ppm: nitrogen-level,
                 soil-moisture-percentage: moisture-level,
                 ambient-temperature-celsius: temperature-reading,
                 soil-salinity-microsiemens: salinity-reading,
                 organic-matter-content-percentage: organic-matter-reading,
                 inspection-verification-status: false,
                 inspector-principal: none
               })
      (ok true)
    )
  )
)

;; Crop quality inspection verification and quality assurance
(define-public (verify-submitted-crop-inspection (farm-location-id uint) (inspection-timestamp uint))
  (begin
    (asserts! (verify-administrative-access-rights tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (verify-farm-location-exists farm-location-id) (err ERR-RECORD-NOT-FOUND))
    (asserts! (validate-timestamp-within-bounds inspection-timestamp) (err ERR-INVALID-DATA-FORMAT))
    
    (let ((inspection-key { farm-location-identifier: farm-location-id, inspection-timestamp: inspection-timestamp }))
      (let ((existing-inspection (map-get? crop-quality-inspection-records inspection-key)))
        (asserts! (is-some existing-inspection) (err ERR-RECORD-NOT-FOUND))
        
        (let ((inspection-data (unwrap! existing-inspection (err ERR-RECORD-NOT-FOUND))))
          (asserts! (not (get inspection-verification-status inspection-data)) (err ERR-ALREADY-VERIFIED))
          
          (map-set crop-quality-inspection-records
                   inspection-key
                   (merge inspection-data
                          {
                            inspection-verification-status: true,
                            inspector-principal: (some tx-sender)
                          }))
          (ok true)
        )
      )
    )
  )
)

(define-public (revoke-inspection-verification-status (farm-location-id uint) (inspection-timestamp uint))
  (begin
    (asserts! (check-contract-owner-status tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (verify-farm-location-exists farm-location-id) (err ERR-RECORD-NOT-FOUND))
    (asserts! (validate-timestamp-within-bounds inspection-timestamp) (err ERR-INVALID-DATA-FORMAT))
    
    (let ((inspection-key { farm-location-identifier: farm-location-id, inspection-timestamp: inspection-timestamp }))
      (let ((existing-inspection (map-get? crop-quality-inspection-records inspection-key)))
        (asserts! (is-some existing-inspection) (err ERR-RECORD-NOT-FOUND))
        
        (let ((inspection-data (unwrap! existing-inspection (err ERR-RECORD-NOT-FOUND))))
          (asserts! (get inspection-verification-status inspection-data) (err ERR-RECORD-NOT-FOUND))
          
          (map-set crop-quality-inspection-records
                   inspection-key
                   (merge inspection-data
                          {
                            inspection-verification-status: false,
                            inspector-principal: none
                          }))
          (ok true)
        )
      )
    )
  )
)

;; Data retrieval and query functions for transparency
(define-read-only (get-crop-quality-inspection-data (farm-location-id uint) (inspection-timestamp uint))
  (map-get? crop-quality-inspection-records { farm-location-identifier: farm-location-id, inspection-timestamp: inspection-timestamp })
)

(define-read-only (get-farm-location-details (location-identifier uint))
  (map-get? farm-monitoring-location-registry location-identifier)
)

(define-read-only (get-agency-registration-details (agency-identifier uint))
  (map-get? agricultural-inspection-agency-registry agency-identifier)
)

(define-read-only (get-platform-coordinator-list)
  (var-get authorized-platform-coordinators)
)

(define-read-only (get-contract-owner-address)
  (var-get contract-owner-address)
)

;; Agricultural quality assessment and regulatory compliance
(define-read-only (evaluate-crop-quality-compliance (farm-location-id uint) (inspection-timestamp uint))
  (let ((inspection-data (get-crop-quality-inspection-data farm-location-id inspection-timestamp)))
    (if (is-some inspection-data)
      (let ((quality-parameters (unwrap-panic inspection-data)))
        (and 
          (get inspection-verification-status quality-parameters)
          (>= (get soil-acidity-level-ph quality-parameters) optimal-ph-level-minimum)
          (<= (get soil-acidity-level-ph quality-parameters) optimal-ph-level-maximum)
          (>= (get nutrient-nitrogen-concentration-ppm quality-parameters) minimum-nitrogen-concentration-required)
          (<= (get soil-moisture-percentage quality-parameters) maximum-moisture-safe-level)
          (<= (get ambient-temperature-celsius quality-parameters) maximum-temperature-optimal-level)
        )
      )
      false
    )
  )
)

(define-read-only (generate-crop-quality-compliance-report (farm-location-id uint) (inspection-timestamp uint))
  (let ((inspection-data (get-crop-quality-inspection-data farm-location-id inspection-timestamp)))
    (if (is-some inspection-data)
      (let ((quality-parameters (unwrap-panic inspection-data)))
        (ok {
          ph-level-meets-optimal-standards: (and (>= (get soil-acidity-level-ph quality-parameters) optimal-ph-level-minimum) 
                                               (<= (get soil-acidity-level-ph quality-parameters) optimal-ph-level-maximum)),
          nitrogen-meets-requirements: (>= (get nutrient-nitrogen-concentration-ppm quality-parameters) minimum-nitrogen-concentration-required),
          moisture-within-acceptable-limits: (<= (get soil-moisture-percentage quality-parameters) maximum-moisture-safe-level),
          temperature-within-optimal-parameters: (<= (get ambient-temperature-celsius quality-parameters) maximum-temperature-optimal-level),
          inspection-officially-verified: (get inspection-verification-status quality-parameters),
          overall-crop-quality-assessment: (evaluate-crop-quality-compliance farm-location-id inspection-timestamp)
        })
      )
      (err ERR-RECORD-NOT-FOUND)
    )
  )
)

;; Platform analytics and comprehensive reporting
(define-read-only (get-platform-operational-statistics)
  (ok {
    total-active-farm-locations: (- (var-get next-farm-location-id) u1),
    total-registered-agencies: (- (var-get next-agency-registration-id) u1),
    current-platform-coordinator-count: (len (var-get authorized-platform-coordinators)),
    platform-contract-owner: (var-get contract-owner-address)
  })
)

;; Contract ownership transfer and governance management
(define-public (transfer-contract-ownership (new-owner-address principal))
  (begin
    (asserts! (check-contract-owner-status tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (not (is-eq new-owner-address (var-get contract-owner-address))) (err ERR-INVALID-PARAMETERS))
    
    (var-set contract-owner-address new-owner-address)
    (ok true)
  )
)

(define-public (renounce-ownership-to-coordinators)
  (begin
    (asserts! (check-contract-owner-status tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
    (asserts! (> (len (var-get authorized-platform-coordinators)) u0) (err ERR-INVALID-PARAMETERS))
    
    (var-set contract-owner-address (unwrap! (element-at (var-get authorized-platform-coordinators) u0) 
                                           (err ERR-RECORD-NOT-FOUND)))
    (ok true)
  )
)