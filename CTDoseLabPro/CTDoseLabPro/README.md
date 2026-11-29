# CT Dose Lab Pro

A virtual CT physics laboratory for MATLAB: simulate scans of **five real, de-identified CT slices**
and a QA phantom, then measure dose, noise, resolution and lesion detectability the way a medical
physicist would. Modern dark GUI, packaged as a standard MATLAB project.

**Requirements:** MATLAB R2021a or newer, Image Processing Toolbox.
**Run:** unzip, open the folder in MATLAB, type `CTDoseLabPro`.
**Headless check:** `run('tests/smokeTest.m')`

## What is inside

| Workspace | What it does |
|---|---|
| **Scan** | Polychromatic acquisition, Poisson noise, FBP (5 kernels) or SIRT+TV, sinogram, truth vs recon, **local noise map**, 2-ROI CNR tool |
| **Quality** | MTF (circular edge), NPS radial + 2D, CTDIvol, **SSDE (AAPM TG-204)**, noise, RMSE, SSIM, PSNR |
| **Detectability** | Non-prewhitening observer d' for virtual lesions 4-24 mm, contrast-detail curve |
| **Dose Lab** | Same patient at 100/50/25/12.5/6.25% dose, with Gaussian / median / NLM / TV denoisers, SSIM and residual-noise curves |
| **Dual-Energy** | 80/140 kV (+tin-like filter) acquisition, per-ray Newton water/bone decomposition, **virtual monoenergetic images 40-140 keV**, spectral HU curve of any ROI |
| **Sweeps** | Automatic mAs / kVp / views sweeps: noise-vs-dose slope, d' vs dose, figure of merit d'^2/dose |
| **Physics / About** | Model description and limitations, sample metadata |

## Samples (samples/*.mat)

| # | Slice | Notes |
|---|---|---|
| 1 | Head CT, hypodense lesion | 140 kVp, 5 mm, 0.48 mm pixels |
| 2 | Abdomen, pancreas protocol | contrast-enhanced, largest patient (34 cm FOV) |
| 3 | Head, skull base | strong beam-hardening / streak potential |
| 4 | Lumbar spine, targeted FOV | 0.29 mm pixels, truncated anatomy |
| 5 | Thoracic spine, 128x128 | already noisy original data |
| QA | Built-in 20 cm phantom | skull ring, edge insert, six 4-24 mm discs, uniform region |

Slices come from the DICOM test-image collection distributed with the open-source **pydicom** project
(de-identified). Couch removed, cropped to the patient. Check the upstream terms before redistributing
beyond educational use. You can also import your own slice (DICOM, MAT with `hu`, PNG) with the **Import slice** tile.

## Physics model (short)

1. HU image -> water/bone volume fractions reproducing mu(70 keV).
2. Transmission = sum over 23 energy bins (30-140 keV) of Kramers spectrum x Al filtration x detector weight.
3. Poisson + electronic noise, log transform, optional water beam-hardening linearisation.
4. Noise and NPS from the **difference of two noise realisations** (anatomy cancels), so they work on patient data.
5. MTF from a circular edge on the QA phantom; patient d' reuses the MTF measured at identical recon settings.
6. AEC: mAs ~ exp(0.6 mu (D-20 cm)), so large patients receive more dose, as on a real scanner.
7. Dual-energy: per-ray Gauss-Newton decomposition, VMI = mu_w(E) W + mu_b(E) B.

Limitations: 2D parallel-beam, simplified attenuation tables, no scatter/focal-spot blur, contrast media
modelled with the bone-like basis. Educational use only.

## Suggested experiments (thesis chapters)

* **Dose-noise law:** sweep mAs, confirm the log-log slope is close to -0.5.
* **Kernel trade-off:** Ram-Lak vs Hamming vs Hann: MTF50 against noise at fixed dose.
* **FBP vs SIRT+TV:** matched dose, compare NPS shape, MTF and d' of small lesions.
* **Size dependence:** compare noise, SSDE and d' across the head / abdomen samples with AEC on and off.
* **Low-dose denoising:** at which dose does NLM or TV keep SSIM above 0.9 on each organ?
* **kVp optimisation:** figure of merit d'^2/dose vs kVp for the skull-base and abdomen slices.
* **Dual-energy:** VMI noise vs keV, spectral curves of bone and contrast-enhanced vessels.

## Project layout

```
CTDoseLabPro.m      GUI application
+ctlab/             simulation engine (physics, phantoms, recon, metrics, dual-energy, denoise, sweeps)
samples/            five real CT slices (.mat) + previews
tests/smokeTest.m   headless verification
```
