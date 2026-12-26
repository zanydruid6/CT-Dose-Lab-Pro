![CT Dose Lab Pro cover](cover.png)

<div align="center">

# CT Dose Lab Pro

**An interactive, physics-based CT imaging simulator and quality assurance laboratory, in MATLAB.**

![CT](https://img.shields.io/badge/Modality-Computed_Tomography-0369a1?style=for-the-badge)
![Dose](https://img.shields.io/badge/Focus-Dose_Optimisation-0f766e?style=for-the-badge)
[![MATLAB](https://img.shields.io/badge/MATLAB-e16737?style=for-the-badge)](https://github.com/zanydruid6/CT-Dose-Lab-Pro)
[![Stars](https://img.shields.io/github/stars/zanydruid6/CT-Dose-Lab-Pro?style=for-the-badge)](https://github.com/zanydruid6/CT-Dose-Lab-Pro/stargazers)
[![Forks](https://img.shields.io/github/forks/zanydruid6/CT-Dose-Lab-Pro?style=for-the-badge)](https://github.com/zanydruid6/CT-Dose-Lab-Pro/forks)
[![Last commit](https://img.shields.io/github/last-commit/zanydruid6/CT-Dose-Lab-Pro?style=for-the-badge)](https://github.com/zanydruid6/CT-Dose-Lab-Pro/commits)
![Status](https://img.shields.io/badge/Status-Educational_%2F_Research-blue?style=for-the-badge)

[Repository](https://github.com/zanydruid6/CT-Dose-Lab-Pro)

</div>

---

## Overview

CT Dose Lab Pro is a physics-based CT simulation and analysis platform for exploring image reconstruction, image quality, radiation dose optimisation, lesion detectability, and dual-energy CT. It is designed for **medical physics education, CT imaging research, algorithm development, and thesis-level experimentation**.

## Features

| Module | Description |
|---|---|
| **Scan** | Polychromatic CT acquisition, noise, FBP and SIRT+TV reconstruction, noise mapping, and ROI-based CNR analysis. |
| **Quality** | MTF, noise power spectrum (NPS), CTDIvol, SSDE, SSIM, and PSNR. |
| **Detectability** | Non-prewhitening observer detectability (d-prime) and contrast-detail curves for virtual lesions. |
| **Dose Lab** | Image quality at 100%, 50%, 25%, 12.5%, and 6.25% dose, with optional denoising. |
| **Dual-Energy** | 80/140 kV acquisition, water/bone decomposition, and virtual monoenergetic images from 40 to 140 keV. |
| **Sweeps** | Automatic evaluation of mAs, kVp, and projection views against noise, dose, and detectability. |
| **Physics / About** | Physical model descriptions and sample metadata. |

The dark-themed interface has a clickable CT sample gallery, interactive image visualisation, ROI selection and analysis, quantitative graphs, and six live KPI cards: CTDIvol, SSDE, noise (HU), SSIM / PSNR, MTF50, and d-prime.

## Sample data

Five de-identified CT slices from the open-source [pydicom](https://github.com/pydicom/pydicom) test images are included, cropped to patient anatomy with the couch removed: head with a hypodense lesion, contrast-enhanced abdomen (pancreas protocol), skull base, lumbar spine, and a small 128 x 128 thoracic spine slice. A built-in QA phantom and custom DICOM, MAT, or PNG import are also available. Please review the original dataset licensing before sharing the samples.

## Key capabilities

- **Acquisition and reconstruction:** polychromatic simulation, filtered back projection (FBP), SIRT with total variation (TV) regularisation, local noise maps, and two-ROI contrast-to-noise ratio.
- **Image quality:** MTF, NPS, CTDIvol, SSDE, SSIM, and PSNR. Noise is estimated from the difference between two independent noise realisations, so it can be assessed on real anatomical images.
- **Lesion detectability:** non-prewhitening observer d-prime, contrast-detail analysis, and virtual lesions from 4 to 24 mm.
- **Dose optimisation:** progressive dose reduction down to 6.25%, with Gaussian, median, non-local means (NLM), and TV denoising.
- **Dual-energy CT:** 80/140 kV simulation, water and bone material decomposition, virtual monoenergetic imaging (40 to 140 keV), and ROI-based spectral HU analysis.
- **Parameter sweeps:** mAs, kVp, and projection views, plotted as noise vs dose, d-prime vs dose, and d-prime squared over dose.

## Preliminary validation

Evaluated in Python using all five real CT samples (preliminary model validation, not clinical validation):

- Default settings produced approximately **14-18 HU** image noise across the five samples, and automatic exposure control assigned higher tube current to larger patients.
- In dual-energy decomposition on the contrast-enhanced abdomen slice, the 70 keV virtual monoenergetic image showed approximately **0 HU mean bias** in the evaluated region, and noise increased at lower energies, as expected.

## Tech stack

| Layer | Technology |
|---|---|
| Language | MATLAB |
| Architecture | `+ctlab` package: acquisition, reconstruction, dose, detectability, dual-energy, sweeps |
| Samples | Five `.mat` CT slices with preview images |
| Tests | `tests/smokeTest.m` |

## How to run

The app code lives in the nested `CTDoseLabPro/CTDoseLabPro` folder:

```bash
git clone https://github.com/zanydruid6/CT-Dose-Lab-Pro.git
```

Then in MATLAB, open that folder and run the main entry point:

```matlab
cd('CT-Dose-Lab-Pro/CTDoseLabPro/CTDoseLabPro')
CTDoseLabPro
```

## Model assumptions and limitations

- 2D parallel-beam geometry with simplified attenuation tables.
- No explicit scatter model.
- Model-based dose calculations rather than clinically calibrated dose measurements.
- Simplified spectral and detector modelling.

Suggested experiments include the CT dose-noise relationship, FBP vs SIRT+TV, kVp optimisation, low-dose image quality, denoising comparison, dual-energy decomposition, and lesion detectability versus dose and contrast.

---

## Author

**Hafizur Rahman Chowdhury** ([@zanydruid6](https://github.com/zanydruid6))

Medical Physics and Biomedical Instrumentation, Tampere University.

## Disclaimer

This project is for **educational and research use only**. It is not a medical device, is not clinically validated, and must not be used for clinical diagnosis, treatment planning, or patient-care decisions without independent verification by qualified professionals using commissioned, validated systems. It does not replace clinical CT scanners, validated commercial reconstruction systems, or clinical quality assurance procedures.
