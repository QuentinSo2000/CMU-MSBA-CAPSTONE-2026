# RBC Wealth Management Client Segmentation & Campaign Analysis

> MSBA Capstone Project — Spring 2026

## Project Overview

This project partners with RBC Wealth Management to build a data-driven client segmentation framework using unsupervised learning. Starting from 20+ Salesforce CRM data objects covering ~155,000 party records, we engineered 209 features across demographics, account holdings, transaction history, digital adoption, service tiers, and campaign engagement. After feature selection (→ 43 features) and outlier removal, we applied Gaussian Mixture Models (Python) and Model-Based Clustering via mclust (R) to segment ~18,600 active individual clients into actionable clusters. A downstream campaign analysis links cluster membership to email engagement, retention drivers, and strategic prioritization.

## NDA & Data Access

**All raw and processed data files are protected under NDA with RBC Wealth Management and are NOT included in this repository.** The `.gitignore` is configured to prevent accidental commits of any `.csv` or `.parquet` files.

To reproduce the analysis, you would need the following 19 CSV files from RBC's Salesforce CRM export. See [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md) for the full schema of each table:

- `Party.csv` — Client demographics and investment profiles (~155K rows)
- `PartyRelationship.csv` — Entity/trust-level role relationships (~15.6K rows)
- `BroadridgeAccountRole.csv` — Account-to-party role mappings (~280K rows)
- `BroadridgeAccountToCALAssociation.csv` — Broadridge ↔ CAL account ID mapping (~2.1K rows)
- `BroadridgeAccount.csv` — Core brokerage account details (~83.6K rows)
- `CALAccount.csv` — Credit Access Line accounts (~1.2K rows)
- `HA529Account.csv` — 529 Education Savings accounts (~3.5K rows)
- `HAAnnuityInsuranceAccount.csv` — Annuity and life insurance products (~4.1K rows)
- `HARetirementPlanAccount.csv` — Employer-sponsored retirement plans (~221 rows)
- `YodleeAccount.csv` — Externally aggregated accounts (~5.3K rows)
- `BroadridgeAccountContributionHistory.csv` — Contribution history (~85K rows)
- `BroadridgeAccountDistributionHistory.csv` — Distribution history (~131K rows)
- `Campaign.csv` — Marketing campaign definitions (~700 rows)
- `CampaignMember.csv` — Campaign membership and response tracking (~69K rows)
- `IndividualEmailResult.csv` — Email engagement metrics (~600K rows)
- `Household.csv` — Household groupings (~920 rows)
- `HouseholdPartyRelationship.csv` — Household member relationships (~1.1K rows)
- `HouseholdServiceDetails.csv` — Household service details (~2.4K rows)
- `PartyServiceDetails.csv` — Individual service tier and touch history (~13K rows)
- `PartyWMOandAggregationDetails.csv` — Wealth Management Online adoption (~4.8K rows)

Contact the project sponsor or MSBA Capstone coordinator for data access under the existing NDA.

## Repository Structure

```
.
├── README.md                       # This file
├── DATA_DICTIONARY.md              # Full schema for all 19 NDA-protected data tables
├── requirements.txt                # Python dependencies
├── r_requirements.txt              # R dependencies
├── .gitignore                      # Prevents data file commits
│
├── notebooks/                      # All analysis notebooks (run in order)
│   ├── 01a_party_cleaning.ipynb
│   ├── 01b_party_relationship.ipynb
│   ├── 02a_account_role_features.ipynb
│   ├── 02b_cal_account_mapping.ipynb
│   ├── 03a_broadridge_account_features.ipynb
│   ├── 03b_cal_account_features.ipynb
│   ├── 03c_ha529_account_features.ipynb
│   ├── 03d_ha_annuity_features.ipynb
│   ├── 03e_ha_retirement_features.ipynb
│   ├── 03f_yodlee_account_features.ipynb
│   ├── 04a_contribution_features.ipynb
│   ├── 04b_distribution_features.ipynb
│   ├── 05a_new_feature_extraction.ipynb
│   ├── 05b_master_feature_matrix.ipynb
│   ├── 06_feature_selection_eda.ipynb
│   ├── 07_python_clustering.ipynb
│   └── 08_campaign_analysis.ipynb
│
├── scripts/
│   └── 07_r_clustering.R           # R-based mclust clustering (alternative to 07_python)
│
├── outputs/
│   ├── campaign_figures/           # 3 campaign analysis visualizations (6 removed — contained NDA data)
│   │   ├── fig2_campaign_type_by_cluster.png
│   │   ├── fig4_component_correlation_heatmap.png
│   │   └── fig7_touch_frequency_retention.png
│   ├── eda_figures/                # 4 EDA visualizations
│   │   ├── eda_correlation_heatmap.png
│   │   ├── eda_distributions.png
│   │   ├── eda_flag_prevalence.png
│   │   └── null_rates_05b.png
│   └── aggregate_data/            # Cluster-level statistical results (no client IDs, no AUM)
│       ├── campaign_type_effectiveness_v2.parquet  # open/click rates by campaign type × cluster
│       ├── correlation_results_v2.parquet          # interaction vs retention correlation coefficients
│       └── component_correlation_v2.parquet        # retention component correlations
│
└── data_raw/                       # NOT INCLUDED (NDA) — see DATA_DICTIONARY.md
    └── ...                         # Place CSV files here to reproduce
```

## Pipeline: Notebook Run Sequence

The notebooks must be run in the numbered order below. Each notebook reads inputs from the previous step and writes outputs consumed by later steps.

### Phase 1: Data Cleaning & Identity Resolution

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 1a | `01a_party_cleaning.ipynb` | Filter to active individual clients (24,636). Ordinal-encode income, net worth, risk profile, investment experience. | `Party.csv` | `party_clean.parquet` |
| 1b | `01b_party_relationship.ipynb` | Aggregate entity/trust relationships per party. Compute relationship complexity score. | `PartyRelationship.csv` | `party_relationship_features.parquet` |

### Phase 2: Account Role & Mapping Features

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 2a | `02a_account_role_features.ipynb` | Map account roles (owner, beneficiary, trustee, etc.) and household relations. Compute role diversity score. | `BroadridgeAccountRole.csv` | `account_role_features.parquet` |
| 2b | `02b_cal_account_mapping.ipynb` | Build Broadridge → CAL account ID lookup table. | `BroadridgeAccountToCALAssociation.csv` | `br_to_cal_mapping.parquet` |

### Phase 3: Account-Level Feature Extraction

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 3a | `03a_broadridge_account_features.ipynb` | Aggregate brokerage accounts: FMV, tenure, advisory/retirement/trust flags, investment profile. | `BroadridgeAccount.csv` | `br_account_features.parquet` |
| 3b | `03b_cal_account_features.ipynb` | Credit Access Line: credit limit, outstanding balance, utilization rate. | `CALAccount.csv`, mapping | `cal_account_features.parquet` |
| 3c | `03c_ha529_account_features.ipynb` | 529 plans: balance, state diversification, active status. | `HA529Account.csv` | `ha529_account_features.parquet` |
| 3d | `03d_ha_annuity_features.ipynb` | Annuity/insurance: product types, cash value, death benefit, premium. | `HAAnnuityInsuranceAccount.csv` | `ha_annuity_features.parquet` |
| 3e | `03e_ha_retirement_features.ipynb` | Employer retirement plans (excluded from master — 0% individual overlap). | `HARetirementPlanAccount.csv` | `ha_retirement_features.parquet` |
| 3f | `03f_yodlee_account_features.ipynb` | External aggregated accounts: type diversity, total external assets, sync rate. | `YodleeAccount.csv` | `yodlee_account_features.parquet` |

### Phase 4: Transaction History Features

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 4a | `04a_contribution_features.ipynb` | PYTD/CYTD contributions by type (IRA, employee, employer, rollover). YoY change with PYinCY correction. | `ContributionHistory.csv` | `contribution_features.parquet` |
| 4b | `04b_distribution_features.ipynb` | PYTD/CYTD gross/net distributions, withholding rate, YoY change. | `DistributionHistory.csv` | `distribution_features.parquet` |

### Phase 5: Feature Integration & Selection

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 5a | `05a_new_feature_extraction.ipynb` | Extract WMO digital adoption, service tier, household composition, and campaign engagement features from 4 additional data sources. | Multiple CSVs | `new_features.parquet` |
| 5b | `05b_master_feature_matrix.ipynb` | Left-join all 12 feature tables on partyid. Deduplicate, zero-fill flags, median-impute. Produces 209-column master matrix. | All parquets | `master_features.parquet` |
| 6 | `06_feature_selection_eda.ipynb` | Drop high-null columns (>50%), remove high-correlation pairs (\|r\|>0.85), EDA distributions and correlation analysis. | `master_features.parquet` | `clustering_features.parquet` |

### Phase 6: Clustering

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 7 (Python) | `07_python_clustering.ipynb` | Gaussian Mixture Model: outlier removal (z>5), PCA (8 components, 52% variance), 4-component GMM, silhouette validation. | `clustering_features.parquet` | Cluster labels, diagnostics |
| 7 (R) | `scripts/07_r_clustering.R` | mclust model-based clustering: PCA, BIC model comparison (EII/VII, G=2:4), final 3-cluster solution, silhouette validation. | `master_features.parquet` | Cluster profiles, plots |

### Phase 7: Campaign & Retention Analysis

| Step | Notebook | Description | Input | Output |
|------|----------|-------------|-------|--------|
| 8 | `08_campaign_analysis.ipynb` | Link clusters to email engagement, build 4-component retention score (active contributor, net flow, recency, WMO), analyze campaign type effectiveness, strategic prioritization matrix. | Cluster labels + multiple CSVs | 9 figures, QA report |

## Environment Setup

### Python

```bash
python -m venv capstone_env
source capstone_env/bin/activate    # macOS/Linux
# capstone_env\Scripts\activate     # Windows
pip install -r requirements.txt
```

### R (for notebook 07 alternative)

```r
install.packages(c("arrow", "mclust", "cluster"))
```

### Running the Notebooks

```bash
jupyter notebook
# Open and run notebooks in order: 01a → 01b → 02a → ... → 08
```

**Important**: Before running, place all 19 raw CSV files into a `data_raw/` directory following the folder structure described in `DATA_DICTIONARY.md`. Each notebook expects to read from `data_raw/` and write intermediate outputs to `data_processed/`.

## Key Results

- **Population**: 24,636 active individual clients → 18,681 after outlier removal
- **Features**: 209 engineered features → 43 selected for clustering
- **Python GMM**: 4 clusters identified via BIC-optimal diagonal covariance model
- **R mclust**: 3 clusters with VEI model (varying volume, equal shape)
- **Retention Analysis**: 4-component retention score reveals recency of advisor touch as the most consistent predictor; WMO adoption shows counterintuitive inverse correlation with retention
- **Campaign Insight**: Email engagement has weak correlation with retention overall, but cluster-specific campaign strategies can improve targeting efficiency

## Team

MSBA Capstone Team — Spring 2026

## License

This project is for academic purposes only. All data is proprietary to RBC Wealth Management.
