# Data Dictionary

> **NDA Notice**: All raw data files are provided by RBC Wealth Management under a Non-Disclosure Agreement (NDA) and **cannot be shared publicly**. This document describes the schema, fields, and structure of each data source to enable reproducibility assessment.

## Raw Data Sources (NDA-Protected)

All raw CSV files should be placed in a `data_raw/` directory with the following sub-folder structure:

```
data_raw/
├── 01_identity/
│   ├── Party.csv
│   └── PartyRelationship.csv
├── 02_account_mapping/
│   ├── BroadridgeAccountRole.csv
│   └── BroadridgeAccountToCALAssociation.csv
├── 03_core_account/
│   ├── BroadridgeAccount.csv
│   ├── CALAccount.csv
│   ├── HA529Account.csv
│   ├── HAAnnuityInsuranceAccount.csv
│   ├── HARetirementPlanAccount.csv
│   └── YodleeAccount.csv
├── 04_account_history/
│   ├── BroadridgeAccountContributionHistory.csv
│   └── BroadridgeAccountDistributionHistory.csv
├── Campaign.csv
├── CampaignMember.csv
├── Household.csv
├── HouseholdPartyRelationship.csv
├── HouseholdServiceDetails.csv
├── IndividualEmailResult.csv
├── PartyServiceDetails.csv
└── PartyWMOandAggregationDetails.csv
```

---

### 1. Party.csv (~155,000 rows → filtered to 24,636 active individuals)

Primary client demographic and investment profile table.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Unique client identifier (primary key) |
| PartyType | string | "Individual" or "Entity" |
| PartyStatus | string | "Active", "Inactive", etc. |
| PartyAge | int | Client age in years |
| PartyMaritalStatus | string | Marital status |
| NumberOfDependents | int | Number of dependents |
| AnnualIncome | string | Income bracket (ordinal encoded 0–7) |
| TotalNetWorth | string | Net worth bracket (ordinal encoded 0–7) |
| LiquidNetWorth | string | Liquid net worth bracket (ordinal encoded 0–7) |
| Liabilities | string | Liabilities bracket (ordinal encoded 0–4) |
| TaxBracket | string | Tax bracket (ordinal encoded 0–6) |
| YearsAsAnInvestor | int | Years of investing experience |
| RiskTolerance | string | Risk tolerance level (ordinal: Conservative=1 to Aggressive=5) |
| TimeHorizon | string | Investment time horizon (ordinal: Short-term=1 to Long-term=5) |
| LiquidityNeeds | string | Liquidity needs level (ordinal: None=0 to Significant=4) |
| InvestmentObjective | string | Primary investment goal (ordinal: Capital Preservation=1 to Aggressive Growth=5) |
| FAReliance | string | Financial advisor reliance (ordinal: 0=first investment to 4=relies all the time) |
| InvestmentExperience_* | string | Multiple columns for instrument experience (Stocks, Bonds, Mutual Funds, Options, Margin, Annuities, Alternative Investments, Futures, Active Short Term Trading, Inverse/Leveraged Products, Exchange Traded Funds) |

**Filtering criteria**: PartyType = "Individual", PartyStatus = "Active"

---

### 2. PartyRelationship.csv (~15,600 rows)

Entity/trust-level relationships (NOT individual household relationships).

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | The party who holds a role |
| RelatedPartyId | string | The related entity/trust |
| RelationshipType | string | Role type (e.g., Trustee, Beneficial Owner, Grantor, Power of Attorney) |

**Note**: This table contains entity/trust relationships only. Individual household relationships are in HouseholdPartyRelationship.csv.

---

### 3. BroadridgeAccountRole.csv (~280,000 rows)

Maps parties to their Broadridge brokerage accounts with role information.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| BroadridgeAccountId | string | Brokerage account identifier |
| RoleType | string | Role on account (Primary Owner, Joint Owner, Beneficiary, Trustee, Authorized Signer, etc.) |
| RelationToParty | string | Household relation (Self, Spouse, Child, Parent, Sibling, Other) |

---

### 4. BroadridgeAccountToCALAssociation.csv (~2,100 rows)

ID mapping between Broadridge and CAL (Credit Access Line) accounts.

| Column | Type | Description |
|--------|------|-------------|
| BroadridgeAccountId | string | Brokerage account ID |
| CALAccountNumber | string | Credit access line account number |

---

### 5. BroadridgeAccount.csv (~83,600 rows)

Core brokerage account details.

| Column | Type | Description |
|--------|------|-------------|
| BroadridgeAccountId | string | Account identifier |
| AccountType | string | Account type category |
| AccountStatus | string | Active/Inactive |
| AccountOpenDate | date | Date account was opened |
| FairMarketValue | float | Current fair market value ($) |
| IsAdvisory | bool | Whether advisory/managed account |
| IsRetirement | bool | Whether retirement account (IRA, 401k) |
| IsTrust | bool | Whether trust account |
| IsCustodian | bool | Whether custodial account |
| HasRMD | bool | Whether Required Minimum Distribution applies |
| RiskTolerance | string | Account-level risk tolerance |
| TimeHorizon | string | Account-level time horizon |
| InvestmentObjective | string | Account-level investment objective |
| LiquidityNeeds | string | Account-level liquidity needs |

---

### 6. CALAccount.csv (~1,200 rows)

Credit Access Line accounts (securities-based lending).

| Column | Type | Description |
|--------|------|-------------|
| CALAccountNumber | string | Account identifier |
| CreditLimit | float | Approved credit limit ($) |
| OutstandingBalance | float | Current outstanding balance ($) |
| AccountStatus | string | Active/Inactive |

---

### 7. HA529Account.csv (~3,500 rows)

529 Education Savings Plan accounts.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Account holder |
| AccountBalance | float | Current balance ($) |
| AccountState | string | State of 529 plan registration |
| AccountStatus | string | Active/Inactive |

---

### 8. HAAnnuityInsuranceAccount.csv (~4,100 rows)

Annuity and life insurance products.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Policy holder |
| ProductType | string | Variable Annuity, Fixed Annuity, Life Insurance, etc. |
| CashValue | float | Current cash surrender value ($) |
| DeathBenefit | float | Death benefit amount ($) |
| Premium | float | Premium amount ($) |
| HasProtectedPayments | bool | Whether guaranteed income riders exist |

---

### 9. HARetirementPlanAccount.csv (~221 rows)

Employer-sponsored retirement plans (plan-sponsor level, NOT individual participant).

| Column | Type | Description |
|--------|------|-------------|
| PlanType | string | 401(k), Pension, SIMPLE IRA, etc. |
| ParticipantCount | int | Number of participants |
| PlanBalance | float | Total plan balance ($) |

**Note**: 0% overlap with active individual clients — this is plan-sponsor data. Excluded from the master feature matrix.

---

### 10. YodleeAccount.csv (~5,300 rows)

Externally aggregated accounts (via Yodlee data aggregation service).

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| AccountType | string | Checking, Savings, Investment, Credit, Retirement, Real Estate |
| Balance | float | Reported balance ($) |
| LastSyncDate | date | Last data refresh date |

---

### 11. BroadridgeAccountContributionHistory.csv (~85,000 rows)

Account contribution history (IRA, employee, employer, rollover contributions).

| Column | Type | Description |
|--------|------|-------------|
| BroadridgeAccountId | string | Account identifier |
| ContributionType | string | IRA, Employee, Employer, Rollover |
| CYTD | float | Current Year-to-Date amount ($) |
| PYTD | float | Prior Year-to-Date amount ($) |
| PYinCY | float | Prior-year contributions made in current year ($) — added to PYTD base for true YoY comparison |

---

### 12. BroadridgeAccountDistributionHistory.csv (~131,000 rows)

Account distribution history (gross/net distributions, tax withholding).

| Column | Type | Description |
|--------|------|-------------|
| BroadridgeAccountId | string | Account identifier |
| GrossDistribution_CYTD | float | Current year gross distribution ($) |
| GrossDistribution_PYTD | float | Prior year gross distribution ($) |
| NetDistribution_CYTD | float | Net after withholding ($) |
| FederalWithholding_CYTD | float | Federal tax withheld ($) |
| StateWithholding_CYTD | float | State tax withheld ($) |

---

### 13. Campaign.csv (~700 rows)

Marketing campaign definitions.

| Column | Type | Description |
|--------|------|-------------|
| CampaignId | string | Campaign identifier |
| CampaignName | string | Campaign name |
| CampaignType | string | Email, Event, Webinar, etc. |
| Status | string | Active/Completed/Planned |
| StartDate | date | Campaign start date |
| EndDate | date | Campaign end date |

---

### 14. CampaignMember.csv (~69,000 rows)

Campaign membership and response tracking.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| CampaignId | string | Campaign identifier |
| Status | string | Sent, Responded, etc. |

---

### 15. IndividualEmailResult.csv (~600,000 rows)

Email engagement metrics per client per campaign.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| CampaignId | string | Campaign identifier |
| EmailOpened | bool | Whether email was opened |
| EmailClicked | bool | Whether email link was clicked |
| EmailBounced | bool | Whether email bounced |
| OptOut | bool | Whether client opted out |

---

### 16. Household.csv & HouseholdPartyRelationship.csv

Household grouping and member relationships.

| Column (Household) | Type | Description |
|---------------------|------|-------------|
| HouseholdId | string | Household identifier |
| HouseholdSegment | string | Household service segment |

| Column (HouseholdPartyRelationship) | Type | Description |
|--------------------------------------|------|-------------|
| HouseholdId | string | Household identifier |
| PartyId | string | Client identifier |
| IsClient | bool | Whether party is a client (vs. prospect) |

---

### 17. HouseholdServiceDetails.csv

Household-level service information.

| Column | Type | Description |
|--------|------|-------------|
| HouseholdId | string | Household identifier |
| ServiceLevel | string | Platinum, Gold, Silver, Bronze |

---

### 18. PartyServiceDetails.csv

Individual-level service tier and touch/review history.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| Segment | string | Service segment (A+, A, B, C, D, E, F) |
| ServiceLevel | string | Platinum, Gold, Silver, Bronze |
| ReviewFrequency | string | Annual, Semi-Annual, Quarterly, Monthly |
| TouchFrequency | string | Contact frequency |
| LastTouchDate | date | Last proactive advisor contact |
| LastReviewDate | date | Last portfolio review |

---

### 19. PartyWMOandAggregationDetails.csv

Wealth Management Online (WMO) digital adoption data.

| Column | Type | Description |
|--------|------|-------------|
| PartyId | string | Client identifier |
| IsRegistered | bool | Whether registered for WMO portal |
| HasAggregatedAccounts | bool | Whether external accounts are linked |
| RegistrationDate | date | WMO registration date |

---

## Engineered Features (Intermediate Outputs)

The pipeline produces the following intermediate parquet files (also NDA-protected as they contain derived client data):

| File | Shape | Description |
|------|-------|-------------|
| `party_clean.parquet` | 24,636 × 29 | Cleaned party demographics with ordinal encodings |
| `party_relationship_features.parquet` | 8,543 × 14 | Entity/trust role aggregations per party |
| `account_role_features.parquet` | 149,000 × 27 | Account role diversity and type flags |
| `br_to_cal_mapping.parquet` | 2,115 × 2 | Broadridge → CAL account ID mapping |
| `br_account_features.parquet` | 39,500 × 24 | Broadridge account aggregations |
| `cal_account_features.parquet` | 1,200 × 11 | Credit line utilization features |
| `ha529_account_features.parquet` | 1,500 × 7 | 529 plan features |
| `ha_annuity_features.parquet` | 2,900 × 20 | Annuity/insurance features |
| `ha_retirement_features.parquet` | 219 × 9 | Retirement plan features (excluded — 0% overlap) |
| `yodlee_account_features.parquet` | 1,000 × 16 | External account features |
| `contribution_features.parquet` | 26,000 × 15 | Contribution history features |
| `distribution_features.parquet` | 26,000 × 14 | Distribution history features |
| `new_features.parquet` | 24,636 × 23 | WMO, service tier, household, campaign features |
| `master_features.parquet` | 24,636 × 209 | Full merged feature matrix |
| `clustering_features.parquet` | 24,636 × 43 | Final selected features for clustering |

## Data Access Instructions

To reproduce this analysis, you would need access to the RBC Wealth Management Salesforce CRM data export. Please contact the project sponsor or the MSBA Capstone program coordinator for data access arrangements under the existing NDA.
