
# Advanced CT Imaging Simulator & Quality Assurance Laboratory

An interactive, physics-based CT imaging simulation and analysis platform for exploring image reconstruction, image quality, radiation dose optimisation, lesion detectability, and dual-energy CT.

Designed for **medical physics education, CT imaging research, algorithm development, and thesis-level experimentation.**

## Features

| Module | Description |
|---|---|
| **Scan** | Simulates polychromatic CT acquisition, noise, FBP and SIRT+TV reconstruction, noise mapping, and ROI-based CNR analysis. |
| **Quality** | Measures MTF, noise power spectrum (NPS), CTDIvol, SSDE, SSIM, and PSNR. |
| **Detectability** | Calculates non-prewhitening observer detectability (d′) and contrast-detail curves for virtual lesions. |
| **Dose Lab** | Compares image quality at 100%, 50%, 25%, 12.5%, and 6.25% dose, with optional denoising. |
| **Dual-Energy** | Simulates 80/140 kV acquisition, water/bone decomposition, and virtual monoenergetic images from 40–140 keV. |
| **Sweeps** | Automatically evaluates mAs, kVp, and projection views against noise, dose, and detectability. |
| **Physics / About** | Provides physical model descriptions and sample metadata. |

## Real CT Dataset

The application includes five de-identified CT slices from the open-source [pydicom project](https://github.com/pydicom/pydicom) test images.

The images have been cropped to focus on patient anatomy, with the patient couch removed.

| Sample | Description |
|---|---|
| Head CT | Contains a hypodense lesion. |
| Abdomen CT | Contrast-enhanced pancreas protocol; largest patient in the dataset. |
| Skull Base | Demonstrates susceptibility to beam-hardening streak artefacts. |
| Lumbar Spine | Targeted field-of-view reconstruction. |
| Thoracic Spine | Small 128 × 128 slice with pre-existing noise. |

Additional gallery options:

- **QA Phantom:** Built-in quality assurance phantom.
- **Custom Import:** Import your own DICOM, MAT, or PNG slice.

## Key Capabilities

### 1. CT Acquisition & Reconstruction

- Polychromatic CT acquisition simulation.
- Filtered Back Projection (FBP).
- SIRT with Total Variation (TV) regularisation.
- Local noise maps.
- Two-ROI contrast-to-noise ratio (CNR).

### 2. Image Quality Assessment

Quantitative image quality metrics:

- Modulation Transfer Function (MTF).
- Noise Power Spectrum (NPS).
- CTDIvol.
- Size-Specific Dose Estimate (SSDE).
- Structural Similarity Index (SSIM).
- Peak Signal-to-Noise Ratio (PSNR).

Noise is estimated using the difference between two independent noise realisations, allowing assessment on real anatomical images.

### 3. Lesion Detectability

- Non-prewhitening observer detectability index (d′).
- Contrast-detail analysis.
- Virtual lesion simulation.
- Lesion diameters from 4 to 24 mm.

### 4. Radiation Dose Optimisation

Investigate image quality under progressive dose reduction:

| Dose Level |
|---|
| 100% |
| 50% |
| 25% |
| 12.5% |
| 6.25% |

Available denoising algorithms:

- Gaussian filtering
- Median filtering
- Non-Local Means (NLM)
- Total Variation (TV)

### 5. Dual-Energy CT

- 80/140 kV simulated acquisition.
- Water and bone material decomposition.
- Virtual monoenergetic imaging (40–140 keV).
- Interactive ROI-based spectral HU analysis.

### 6. Automated Parameter Sweeps

Investigate the influence of:

- Tube current (mAs).
- Tube voltage (kVp).
- Number of projection views.

Performance plots:

- Noise vs dose.
- d′ vs dose.
- d′²/dose figure of merit.

## User Interface

The application features a dark-themed interactive interface with:

- Clickable CT sample gallery.
- Interactive image visualisation.
- ROI selection and analysis.
- Quantitative graphs.
- Six live KPI cards.

**Live KPIs:**

| Indicator | Measurement |
|---|---|
| CTDIvol | Volume CT dose index |
| SSDE | Size-specific dose estimate |
| Noise | Image noise (HU) |
| SSIM / PSNR | Image similarity |
| MTF50 | Spatial resolution |
| d′ | Observer detectability |

## Preliminary Validation

The simulation was evaluated in Python using all five real CT samples.

**Image noise**
- Default settings produced approximately 14–18 HU noise across the five samples.
- Automatic exposure control assigns higher tube current to larger patients.

**Dual-energy decomposition**
- Tested using the real contrast-enhanced abdomen CT slice.
- The 70 keV virtual monoenergetic image demonstrated approximately 0 HU mean bias in the evaluated region.
- Noise increased at lower virtual monoenergetic energies, as expected.

These are preliminary model-validation results, not clinical validation.

## Physical Model & Limitations

Current simulation assumptions:

- 2D parallel-beam geometry.
- Simplified attenuation tables.
- No explicit scatter model.
- Model-based dose calculations rather than clinically calibrated dose measurements.
- Simplified spectral and detector modelling.

**Important:** This application is intended for educational and research purposes. It is not a clinically validated diagnostic or patient dosimetry tool.

## Suggested Research & Thesis Experiments

1. CT dose–noise relationship.
2. FBP vs SIRT+TV reconstruction.
3. Tube voltage (kVp) optimisation.
4. Low-dose CT image quality assessment.
5. Comparison of denoising algorithms.
6. Dual-energy CT material decomposition.
7. Lesion detectability versus dose and contrast.

### Future Development

- Fan-beam CT acquisition geometry.
- Improved polychromatic spectrum modelling.
- Detector response and scatter modelling.
- Channelised Hotelling Observer (CHO).
- Advanced material decomposition.
- Automated acquisition parameter optimisation.

## Dataset & Licensing

The five CT samples originate from the [pydicom project](https://github.com/pydicom/pydicom).

Please review the original dataset licensing and redistribution terms before sharing the samples.

## Disclaimer

This is an educational and research simulation tool. It does not replace clinical CT scanners, validated commercial reconstruction systems, or clinical quality assurance procedures.

---

**Keywords:** Medical Physics · Computed Tomography · CT Reconstruction · Radiation Dosimetry · Image Quality · Low-Dose CT · Dual-Energy CT · Image Processing · Lesion Detectability
