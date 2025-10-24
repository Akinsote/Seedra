# AgroChain: Decentralized Agricultural Supply Chain & Food Safety Platform

## Overview

AgroChain is a blockchain-based infrastructure built on the Stacks blockchain that enables real-time crop quality tracking, verification, and food safety compliance. The platform leverages IoT sensors, certified inspectors, and distributed governance protocols to ensure agricultural transparency and traceability throughout the supply chain.

## Core Features

### 1. Decentralized Governance
- Multi-signature coordination system with up to 10 platform coordinators
- Contract ownership management with transfer and renunciation capabilities
- Distributed authority for critical platform operations

### 2. Farm Monitoring Network
- Geographic farm location registry with precise GPS coordinates
- Support for multiple crop classifications (wheat, corn, rice, soybean, cotton, vegetables, fruits, barley, sugarcane, coffee)
- Active/inactive farm status management

### 3. IoT Sensor Integration
- Certified sensor operator registry for data submission authorization
- Real-time crop quality parameter tracking including:
  - Soil pH levels (precision: 0.01)
  - Nitrogen concentration (PPM)
  - Soil moisture percentage
  - Ambient temperature (Celsius)
  - Soil salinity (microsiemens/cm)
  - Organic matter content

### 4. Inspection & Verification System
- Agricultural inspection agency registration and accreditation management
- Two-stage verification process: data submission and official verification
- Immutable inspection records with timestamp and location tracking
- Inspector attribution for accountability

### 5. Quality Compliance Assessment
- Automated evaluation against agricultural safety standards
- Comprehensive compliance reporting for regulatory requirements
- Real-time quality status for supply chain participants

## Technical Architecture

### Data Storage

**Crop Quality Inspection Records**
- Composite key: farm location ID + inspection timestamp
- Parameters: pH, nitrogen, moisture, temperature, salinity, organic matter
- Verification status and inspector attribution

**Farm Monitoring Locations**
- Unique location identifier with auto-increment
- GPS coordinates with 6-decimal precision (multiplied by 1,000,000)
- Crop type and operational status

**Inspection Agency Registry**
- Agency designation and headquarters location
- Active accreditation status tracking

**Sensor Operator Certification**
- Principal-based authorization mapping
- Active/inactive certification status

### Constants & Thresholds

**Agricultural Safety Standards**
- Optimal pH range: 5.5 - 7.5
- Minimum nitrogen concentration: 20 PPM
- Maximum moisture level: 80%
- Maximum temperature: 35°C

**Geographic Boundaries**
- Latitude range: -90° to +90°
- Longitude range: -180° to +180°

**System Constraints**
- Maximum platform coordinators: 10
- Maximum pH measurement: 14.00
- Maximum temperature measurement: 100°C
- Maximum timestamp value: 281,474,976,710,655 (uint64 max)

### Error Codes

- `ERR-UNAUTHORIZED-ACCESS (u1)`: Insufficient permissions
- `ERR-INVALID-DATA-FORMAT (u2)`: Invalid data format or structure
- `ERR-RECORD-NOT-FOUND (u3)`: Requested record does not exist
- `ERR-ALREADY-VERIFIED (u4)`: Inspection already verified
- `ERR-VALUE-OUT-OF-RANGE (u5)`: Value exceeds acceptable range
- `ERR-INVALID-PARAMETERS (u6)`: Invalid function parameters
- `ERR-DUPLICATE-RECORD (u7)`: Record already exists
- `ERR-CAPACITY-EXCEEDED (u8)`: Maximum capacity reached

## Public Functions

### Platform Initialization

**initialize-agricultural-tracking-platform**
- Initializes the platform (owner-only)
- Returns: `(ok true)` on success

### Coordinator Management

**add-platform-coordinator**
- Parameters: `new-coordinator-address (principal)`
- Authorization: Owner or existing coordinator
- Returns: `(ok true)` on success

**remove-platform-coordinator**
- Parameters: `coordinator-address-to-remove (principal)`
- Authorization: Owner only
- Returns: `(ok true)` on success

### Sensor Operator Management

**authorize-farm-sensor-operator**
- Parameters: `operator-address (principal)`
- Authorization: Owner or coordinator
- Returns: `(ok true)` on success

**revoke-sensor-operator-authorization**
- Parameters: `operator-address (principal)`
- Authorization: Owner or coordinator
- Returns: `(ok true)` on success

### Inspection Agency Management

**register-agricultural-inspection-agency**
- Parameters: `agency-name (string-ascii 50)`, `agency-address (string-ascii 100)`
- Authorization: Owner or coordinator
- Returns: `(ok agency-identifier)` with new agency ID

**deactivate-agricultural-inspection-agency**
- Parameters: `agency-identifier (uint)`
- Authorization: Owner or coordinator
- Returns: `(ok true)` on success

### Farm Location Management

**create-farm-monitoring-location**
- Parameters: `farm-name (string-ascii 50)`, `latitude-coordinate (int)`, `longitude-coordinate (int)`, `crop-classification (string-ascii 20)`
- Authorization: Owner or coordinator
- Returns: `(ok location-identifier)` with new location ID

**disable-farm-monitoring-location**
- Parameters: `location-identifier (uint)`
- Authorization: Owner or coordinator
- Returns: `(ok true)` on success

### Crop Quality Data Management

**submit-crop-quality-inspection-data**
- Parameters: `farm-location-id`, `inspection-timestamp`, `ph-level-value`, `nitrogen-level`, `moisture-level`, `temperature-reading`, `salinity-reading`, `organic-matter-reading`
- Authorization: Certified sensor operator
- Returns: `(ok true)` on success
- Note: All parameter values are multiplied by 100 for precision

**verify-submitted-crop-inspection**
- Parameters: `farm-location-id (uint)`, `inspection-timestamp (uint)`
- Authorization: Owner or coordinator
- Returns: `(ok true)` on success

**revoke-inspection-verification-status**
- Parameters: `farm-location-id (uint)`, `inspection-timestamp (uint)`
- Authorization: Owner only
- Returns: `(ok true)` on success

### Ownership Management

**transfer-contract-ownership**
- Parameters: `new-owner-address (principal)`
- Authorization: Owner only
- Returns: `(ok true)` on success

**renounce-ownership-to-coordinators**
- Authorization: Owner only
- Transfers ownership to first coordinator in list
- Returns: `(ok true)` on success

## Read-Only Functions

### Data Retrieval

**get-crop-quality-inspection-data**
- Parameters: `farm-location-id (uint)`, `inspection-timestamp (uint)`
- Returns: Inspection record or `none`

**get-farm-location-details**
- Parameters: `location-identifier (uint)`
- Returns: Farm location record or `none`

**get-agency-registration-details**
- Parameters: `agency-identifier (uint)`
- Returns: Agency record or `none`

**get-platform-coordinator-list**
- Returns: List of coordinator principals

**get-contract-owner-address**
- Returns: Current contract owner principal

### Status Checks

**check-user-coordinator-status**
- Parameters: `user-address (principal)`
- Returns: `true` if user is a coordinator

**verify-administrative-access-rights**
- Parameters: `user-address (principal)`
- Returns: `true` if user is owner or coordinator

**verify-sensor-operator-certification**
- Parameters: `operator-address (principal)`
- Returns: `true` if operator is certified

### Quality Assessment

**evaluate-crop-quality-compliance**
- Parameters: `farm-location-id (uint)`, `inspection-timestamp (uint)`
- Returns: `true` if inspection meets all quality standards

**generate-crop-quality-compliance-report**
- Parameters: `farm-location-id (uint)`, `inspection-timestamp (uint)`
- Returns: Detailed compliance report with individual parameter assessments

### Analytics

**get-platform-operational-statistics**
- Returns: Platform statistics including total locations, agencies, coordinators, and owner

## Usage Examples

### Setting Up a Farm Location

```clarity
;; Register a new farm location
(contract-call? .agrochain create-farm-monitoring-location
  "Green Valley Farm"
  40748817  ;; 40.748817° N latitude
  -73985428 ;; -73.985428° W longitude
  "corn")
```

### Submitting Crop Quality Data

```clarity
;; Submit inspection data from IoT sensor
(contract-call? .agrochain submit-crop-quality-inspection-data
  u1          ;; farm-location-id
  u1698076800 ;; inspection-timestamp (Unix timestamp)
  u650        ;; pH 6.50
  u2500       ;; 25 PPM nitrogen
  u6000       ;; 60% moisture
  u2500       ;; 25°C temperature
  u1500       ;; 1500 µS/cm salinity
  u350)       ;; 3.5% organic matter
```

### Verifying Inspection Data

```clarity
;; Verify submitted inspection as coordinator
(contract-call? .agrochain verify-submitted-crop-inspection
  u1          ;; farm-location-id
  u1698076800) ;; inspection-timestamp
```

### Checking Compliance

```clarity
;; Generate compliance report
(contract-call? .agrochain generate-crop-quality-compliance-report
  u1          ;; farm-location-id
  u1698076800) ;; inspection-timestamp
```

## Security Considerations

1. **Authorization Layers**: Three-tier access control (owner, coordinators, sensor operators)
2. **Immutable Records**: Inspection data cannot be modified once submitted
3. **Verification Trail**: All verifications include inspector attribution
4. **Input Validation**: Comprehensive validation for all parameters and geographic coordinates
5. **Duplicate Prevention**: Checks prevent duplicate records for same location-timestamp combination

## Deployment Checklist

1. Deploy contract to Stacks blockchain
2. Initialize platform using `initialize-agricultural-tracking-platform`
3. Add platform coordinators for distributed governance
4. Register inspection agencies
5. Authorize sensor operators
6. Create farm monitoring locations
7. Begin accepting inspection data from certified operators

## Integration Guidelines

### IoT Sensor Integration
- Sensors must be operated by certified principals
- Data submission requires exact timestamp and location ID
- All measurements must be multiplied by 100 for precision
- Implement retry logic for failed submissions

### API Integration
- Use read-only functions for data retrieval
- Implement event listeners for verification status changes
- Cache frequently accessed farm locations and agency data
- Batch compliance checks for multiple inspections

### Mobile Application Integration
- Display real-time compliance status for consumers
- Provide QR code scanning for farm location lookup
- Show complete inspection history with verification status
- Enable push notifications for new verified inspections