Advanced CT Imaging Simulator & Quality Assurance Laboratory

An interactive, physics-based CT imaging simulation and analysis application designed for exploring image reconstruction, image quality, radiation dose, detectability, and dual-energy CT.

The application combines simulated CT acquisition, reconstruction algorithms, quantitative image quality assessment, dose optimisation, and virtual lesion detection in a single interactive interface.

It is intended for medical physics education, CT imaging research, algorithm development, and thesis-level experimentation.

1. Real CT Sample Dataset

The application includes five de-identified CT slices sourced from the open-source pydicom project test images.

The images have been preprocessed by removing the patient couch and cropping the field of view to focus on patient anatomy.

The Five Real Samples

No.

Sample

Description

1

Head CT

Contains a hypodense lesion.

2

Abdomen CT

Contrast-enhanced pancreas protocol; largest patient in the dataset.

3

Skull Base CT

Demonstrates susceptibility to beam-hardening streak artefacts.

4

Lumbar Spine CT

Targeted field-of-view reconstruction.

5

Thoracic Spine CT

Small 128 × 128 image with pre-existing noise.

Two additional options are available in the sample gallery:

QA Phantom: Built-in quality assurance phantom for controlled measurements.

Custom Import: Import your own DICOM, MAT, or PNG slice.

2. Application Features

The application is organised into six main modules.

2.1 Scan – CT Acquisition and Reconstruction

Simulates a polychromatic CT acquisition with realistic noise modelling.

Features:

Simulated X-ray acquisition.

Polychromatic attenuation modelling.

Filtered Back Projection (FBP) reconstruction.

Simultaneous Iterative Reconstruction Technique (SIRT) with Total Variation (TV) regularisation.

Local image noise mapping.

Two-ROI contrast-to-noise ratio (CNR) analysis.

2.2 Quality – Quantitative Image Quality Assessment

Evaluates reconstructed image quality using established imaging physics metrics.

Metric

Purpose

MTF

Modulation Transfer Function

NPS

Noise Power Spectrum

CTDIvol

Volume Computed Tomography Dose Index

SSDE

Size-Specific Dose Estimate

SSIM

Structural Similarity Index

PSNR

Peak Signal-to-Noise Ratio

Noise is estimated using the difference between two independent noise realisations. This allows noise assessment directly on real anatomical images without requiring uniform phantom regions.

2.3 Detectability – Virtual Lesion Analysis

Evaluates the detectability of simulated lesions using a non-prewhitening observer.

Features:

Non-prewhitening observer detectability index (d′).

Contrast-detail analysis.

Virtual lesion simulation.

Lesion diameters ranging from 4 to 24 mm.

Detectability assessment under different imaging conditions.

2.4 Dose Lab – Radiation Dose Optimisation

Investigates the relationship between radiation dose and image quality.

The same patient anatomy can be rescanned at five dose levels:

100%

50%

25%

12.5%

6.25%

Optional image denoising algorithms:

Gaussian filtering

Median filtering

Non-Local Means (NLM)

Total Variation (TV) denoising

This module enables comparison of noise reduction, structural preservation, and image quality at reduced radiation doses.

2.5 Dual-Energy CT – Spectral Imaging

Simulates dual-energy CT acquisition using 80 kV and 140 kV spectra.

Features:

Dual-energy image acquisition.

Water and bone material decomposition.

Virtual monoenergetic image reconstruction.

Energy selection from 40 to 140 keV.

Spectral HU curve analysis.

Interactive ROI-based material evaluation.

2.6 Sweeps – Automated Parameter Optimisation

Automatically evaluates the effect of acquisition parameters on image quality and radiation dose.

Supported parameter sweeps:

Tube current (mAs).

Tube voltage (kVp).

Number of projection views.

Generated plots include:

Noise versus radiation dose.

Detectability index (d′) versus dose.

Figure of merit (d′²/dose).

Additional sections:

Physics: Mathematical and physical model descriptions.

About: Application information and sample metadata.

3. User Interface

The application features a modern dark-themed interface with:

Clickable CT sample gallery.

Interactive image visualisation.

Six live key performance indicator (KPI) cards.

Real-time image quality measurements.

Interactive ROI selection.

Quantitative graphs and analysis tools.

Live KPI Indicators

KPI

Measurement

CTDIvol

Volume CT dose index

SSDE

Patient-size-specific dose estimate

Noise

Image noise in HU

SSIM / PSNR

Image similarity and fidelity

MTF50

Spatial resolution

d′

Observer detectability index

4. Preliminary Validation and Testing

The simulation was evaluated in Python using the five real CT samples.

4.1 Image Noise

At default simulation settings, measured noise was approximately 14–18 HU across all five samples.

Automatic exposure control (AEC) assigns higher tube current to larger patients, reproducing the expected qualitative behaviour of clinical CT exposure modulation.

4.2 Dual-Energy Material Decomposition

Dual-energy decomposition was tested using the real contrast-enhanced abdomen CT slice.

The 70 keV virtual monoenergetic image demonstrated approximately 0 HU mean bias in the evaluated region.

Noise increased at lower virtual monoenergetic energies, consistent with the expected behaviour of low-energy spectral imaging.

These results represent preliminary model validation, not clinical validation.

5. Physical Model and Limitations

The application uses a simplified CT simulation framework.

Current limitations include:

Two-dimensional parallel-beam acquisition geometry.

Simplified attenuation tables.

No explicit X-ray scatter model.

Model-based radiation dose estimates rather than clinically calibrated dose measurements.

Simplified spectral and detector modelling.

Consequently, the simulation is intended for educational and research purposes and should not be used for clinical diagnosis, patient dose estimation, or clinical protocol optimisation.

Dataset licensing: The sample images originate from the pydicom project's test-image collection. Review the applicable licensing and redistribution terms before sharing the samples outside educational use.

6. Suggested Research and Thesis Experiments

The application provides a foundation for several medical physics research projects.

Suggested experiments include:

CT Dose–Noise Relationship: Investigate the relationship between radiation dose and image noise.

Iterative Reconstruction vs FBP: Compare conventional filtered back projection with SIRT and TV regularisation.

Tube Voltage Optimisation: Evaluate the influence of kVp on image quality, noise, and radiation dose.

Low-Dose CT Imaging: Investigate image quality degradation under progressive dose reduction.

Denoising Algorithm Comparison: Evaluate Gaussian, median, NLM, and TV filtering.

Dual-Energy CT Analysis: Investigate material decomposition and virtual monoenergetic imaging.

Lesion Detectability: Study the effect of lesion size, contrast, and radiation dose on observer detectability.

Potential Future Development

Fan-beam CT acquisition geometry.

More realistic polychromatic spectrum modelling.

Improved detector response and scatter modelling.

Channelised Hotelling Observer (CHO).

More advanced material decomposition algorithms.

Automated CT acquisition parameter optimisation.

7. Intended Applications

This project can support:

Medical physics education.

CT image reconstruction research.

Radiation dose optimisation studies.

Image quality assessment.

Low-dose CT research.

Dual-energy CT investigations.

Medical imaging algorithm development.

Undergraduate and master's thesis projects.

8. Disclaimer

This is a research and educational simulation tool. It does not replace clinical CT scanners, validated commercial image reconstruction systems, or clinical quality assurance procedures.

All dose and image quality results should be interpreted within the assumptions and limitations of the underlying simulation model.

Project Area: Medical Physics | Computed Tomography | Image Reconstruction | Radiation Dosimetry | Image Quality Assessment | Dual-Energy CT
