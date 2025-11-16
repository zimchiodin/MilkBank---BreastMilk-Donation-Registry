# MilkBank - Breast Milk Donation Registry

A secure blockchain-based system for managing breast milk donations, donor registration, and allocation tracking on the Stacks network.

## Features

- **Donor Management**: Complete donor registration and approval workflow
- **Quality Tracking**: Record milk quality grades and pasteurization status
- **Inventory Management**: Track storage locations and expiry dates
- **Allocation System**: Match donations with recipients transparently
- **Health Screening**: Document donor health clearance and screening
- **Donation History**: Complete traceability from donor to recipient

## System Components

### Donor Management
- Registration with health screening
- Blood type recording
- Approval workflow with staff authorization
- Total donation tracking

### Donation Tracking
- Volume measurement (ml)
- Collection and expiry dates
- Storage location management
- Quality grading system
- Pasteurization status
- Recipient allocation

## Contract Functions

### Public Functions
- `authorize-staff(staff)` - Authorize milk bank staff (owner only)
- `register-donor(...)` - Register new donor (staff only)
- `approve-donor(donor)` - Approve screened donor (staff only)
- `record-donation(...)` - Record new milk donation (staff only)
- `allocate-donation(...)` - Allocate donation to recipient (staff only)

### Read-Only Functions
- `get-donor-info(donor)` - Retrieve donor information
- `get-donation-record(donor, donation-id)` - Get specific donation details
- `get-donor-donation-count(donor)` - Get total donations by donor
- `is-approved-donor(donor)` - Check donor approval status
- `is-authorized-staff(staff)` - Verify staff authorization
- `is-donation-available(donor, donation-id)` - Check donation availability

## Usage

1. Deploy contract and authorize milk bank staff
2. Staff register potential donors with health screening
3. Approve donors after health clearance
4. Record donations with quality and storage details
5. Allocate donations to recipients in need
6. Track complete chain from donor to recipient

## Safety & Quality

- Health screening requirements
- Approval workflow before donation acceptance
- Expiry date tracking
- Quality grading system
- Pasteurization status recording
- Complete audit trail

## License

MIT License