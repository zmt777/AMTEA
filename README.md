# AMTEA

**Adaptive Multitask Evolutionary Algorithm for Personalized Dynamic Network Biomarker Identification**

MATLAB research code accompanying the manuscript:

> **A Network Entropy Knowledge Transferred Multitask Evolutionary Algorithm for Personalized Dynamic Network Biomarker Identification**  
> Wei-Feng Guo, Mengtong Zhao, Jiangbo Shao, and Kangjia Qiao

AMTEA searches for patient-specific gene modules by coordinating two complementary biological indicators: the dynamic network biomarker (DNB) warning score and network entropy. Each indicator has a main optimization task supported by two component-based auxiliary tasks. All six tasks share a binary gene-selection space and a gene-count minimization objective.

The method and experimental settings below follow the accompanying manuscript. The [`code/`](code/) directory contains the currently shared MATLAB development routines and experiment variants; runtime behavior depends on the selected entry point and its helper functions.

## Problem formulation

For one patient, the input is a fixed personalized gene interaction network (PGIN), written as $G=(V,E,W)$. A binary vector $x\in\{0,1\}^D$ selects the module $S(x)$, with one position per gene and a common gene ordering across tasks. Its size is

$$
f_1(x)=\sum_{d=1}^{D}x_d.
$$

Each task minimizes module size and optimizes its own biological indicator. The two task clusters are:

| Cluster | Task | Biological objective | Role |
| --- | --- | --- | --- |
| Warning score | FMT | Maximize $EWS(S)=C_{in}(S)/C_{out}(S)$ | Main task |
| Warning score | FAT1 | Maximize $C_{in}(S)$ | Internal-abnormality component |
| Warning score | FAT2 | Minimize $C_{out}(S)$ | External-coupling component |
| Network entropy | NMT | Maximize $H(S)=H_v(S)+H_e(S)$ | Main task |
| Network entropy | NAT1 | Maximize $H_v(S)$ | Node-entropy component |
| Network entropy | NAT2 | Maximize $H_e(S)$ | Edge-entropy component |

Here, $C_{in}(S)$ combines the within-module personalized-correlation standard deviation and the absolute mean internal correlation; $C_{out}(S)$ is the absolute mean correlation between the module and its background. The warning-score ratio applies where its denominator is nonzero.

Node entropy describes the distribution of absolute weighted node strengths inside the selected module. Edge entropy describes the distribution of absolute internal edge weights:

$$
H_v(S)=-\sum_{v_i\in S}p_i\log p_i,
\qquad
H_e(S)=-\sum_{(i,j)\in E_S}q_{ij}\log q_{ij}.
$$

The distributions are normalized separately, and zero-probability terms contribute zero. Their unweighted sum provides a structural search preference alongside the warning score. The two main tasks retain separate Pareto trade-offs between module size and their respective biological indicators.

## Method

### Task-aware sparse initialization

Each task first evaluates a provisional set of binary probe masks under its own two objectives. Non-dominated ranks determine gene preferences:

$$
I_{i,d}=\sum_{q\in Q_i}\frac{\mathbf{1}(q_d=1)}{R_i(q)},
\qquad
p_{i,d}=\frac{I_{i,d}}{\sum_{h=1}^{D}I_{i,h}}.
$$

These preferences guide sampling of the formal initial population. Following the activation-count profile adapted from EMO-SKT, the first five requested module sizes are approximately 10%, 20%, 30%, 40%, and 50% of the genes; subsequent counts are sampled uniformly from 1 to $D$. Positions are sampled without replacement using the learned weights, with uniform sampling when the remaining weights sum to zero. A duplicate mask may undergo one active-inactive position exchange while preserving its requested count.

For the manuscript's binary formulation, $Dec=\mathbf{1}_D$ and $x=Mask$. Evolution changes gene membership on the fixed PGIN.

### Within-task search

Each task maintains its own population. Binary tournament selection uses non-dominated rank and crowding distance. Importance-guided mask crossover and mutation generate ordinary offspring, which are evaluated under that task's objectives before environmental selection.

### Selective knowledge transfer

Two routes connect the task populations:

```mermaid
flowchart LR
    subgraph W[Warning-score cluster]
        FMT[FMT: warning score]
        FAT1[FAT1: internal abnormality]
        FAT2[FAT2: external coupling]
        FMT <--> FAT1
        FMT <--> FAT2
        FAT1 <--> FAT2
    end
    subgraph E[Network-entropy cluster]
        NMT[NMT: total entropy]
        NAT1[NAT1: node entropy]
        NAT2[NAT2: edge entropy]
        NMT <--> NAT1
        NMT <--> NAT2
        NAT1 <--> NAT2
    end
    FMT <-->|Inter-cluster route| NMT
```

Arrows show eligible connections; activation is selective. Screening uses populations saved after the within-task updates:

- **Intra-cluster:** a source must have greater recent relative progress than the target. Among eligible sources in the same cluster, select the one with the smallest population distance and activate transfer only below $\theta_{within}$.
- **Inter-cluster:** only FMT and NMT exchange knowledge. The main task with greater relative progress supplies the other, provided their distance is below $\theta_{cross}$. Equal progress activates neither direction.

Population distance is the average normalized Hamming distance over all pairs of individuals. Progress is the relative decrease in the mean minimization-form biological objective. The routes are screened independently from the same snapshots, so a main task can receive both kinds of transfer in one generation.

Each active route requests $\rho=\mathrm{round}(\alpha N)$ candidates, capped by the remaining evaluation budget. Source-guided mask recombination uses a source elite, a target parent, gene importance, and the target population's current mean active fraction. Candidates are evaluated on **both target objectives** and compete with the saved target population through non-dominated sorting and crowding-distance selection.

The manuscript counts every evaluated solution-task pair, including probes, formal initialization, ordinary offspring, and transfer candidates. Final outputs are the separate non-dominated sets from FMT and NMT.

## Experiments in the manuscript

The study uses 218 patient-specific networks from three TCGA cohorts:

| Cohort | Cancer type | Patients with paired normal and tumor samples |
| --- | --- | ---: |
| BRCA | Breast invasive carcinoma | 112 |
| LUSC | Lung squamous cell carcinoma | 49 |
| LUAD | Lung adenocarcinoma | 57 |
| **Total** | | **218** |

PGIN construction follows the Paired-SSN pipeline underlying MMPDNB, using paired expression, reference normal samples, mutation information, and interaction topology. AMTEA operates on the resulting prebuilt networks. Clinical stages and CellMarker reference sets support evaluation rather than gene-selection objectives.

| Setting | Manuscript configuration |
| --- | --- |
| Population size per task, $N$ | 300 |
| Global solution-task evaluation budget, $MaxFE$ | 30,000 |
| Independent runs per instance | 10 |
| Transfer ratio, $\alpha$ | 0.1 |
| Intra-cluster distance threshold, $\theta_{within}$ | 0.1 |
| Inter-cluster distance threshold, $\theta_{cross}$ | 0.12 |

The transfer settings are supported by the manuscript's tested parameter ranges. A larger distance threshold permits more dissimilar populations; the inter-cluster route is additionally restricted to the two main tasks.

Comparisons use **MMPDNB, MTDE, MTEA-D-TSD, EMT-ET, and MO-EMEA**. Evaluation covers hypervolume (HV), overlap-based F-score against selected CellMarker references, stage-wise warning-score and entropy patterns, and KEGG pathway enrichment. Ablations examine indicator components and the two transfer routes.

The manuscript reports the largest mean HV for AMTEA on 188 of 218 warning-score instances and 200 of 218 network-entropy instances, together with the highest reference-marker F-score in all six task-cohort combinations. These are reported study results; the repository update did not rerun the complete cohort experiments.

## MATLAB source and execution

### Environment

- MATLAB; objective and initialization smoke checks were performed with **R2024b**.
- Parallel Computing Toolbox for the parallel entry workflow.
- Statistics and Machine Learning Toolbox for distance calculations used by the supplied routines.

### Main files

| File or group | Purpose |
| --- | --- |
| [`code/FENJIEWUSHANG.m`](code/FENJIEWUSHANG.m) | Entry point for the newly shared six-task experiment workflow |
| [`Init_Main_Population.m`](code/Init_Main_Population.m), [`Init_Main_Population1.m`](code/Init_Main_Population1.m) | Population initialization routines |
| `code/Task_Function*.m` | Biological-objective evaluations and offspring-evaluation variants |
| [`gai1.m`](code/gai1.m), [`generateAuxiliaryOffspring.m`](code/generateAuxiliaryOffspring.m) | Offspring generation |
| [`SKT_final.m`](code/SKT_final.m), [`generate_offspring.m`](code/generate_offspring.m), [`get_task_group_two.m`](code/get_task_group_two.m) | Task grouping and transfer routines |
| [`SparseEA_EnvironmentalSelection1.m`](code/SparseEA_EnvironmentalSelection1.m), [`NDSort.m`](code/NDSort.m) | Environmental selection and non-dominated sorting |
| [`CONS.m`](code/CONS.m), [`Calcons.m`](code/Calcons.m), [`FIX1.m`](code/FIX1.m) | Network constraints and repair utilities |

Additional entry and transfer variants remain in `code/`.

### Input and configuration

The current `FENJIEWUSHANG.m` loads one MAT file per patient and reads its `subnetwork_adjacency` variable as a weighted $D\times D$ adjacency matrix. Preserve a consistent gene ordering and retain the corresponding gene identifiers to interpret selected masks.

Before execution, edit these settings in `FENJIEWUSHANG.m`:

1. The `load(...)` expression: point it to your patient-network files.
2. The `fnum` range: select the patient indices to process.
3. `experiment_num`: the shared entry currently uses **5**; the manuscript reports **10 independent runs** per instance. Set the count and review the per-run population initialization when preparing an independent-run experiment.
4. `popnum`, `Max_CalNum`, and `save_path`: configure the population size, evaluation counter limit, and output directory for the selected workflow.

The manuscript's transfer controls and global evaluation-accounting rules are defined in the method above; inspect the chosen development routines when configuring a reproduction study.

From the repository root in MATLAB, run:

```matlab
addpath(fullfile(pwd, 'code'));
FENJIEWUSHANG;
```

The entry creates a local parallel pool when needed and closes it after processing.

### Saved results

The current entry writes three groups of MAT files under `save_path`, indexed by patient and experiment:

| Subdirectory | File pattern | Contents of MAT variable `data` |
| --- | --- | --- |
| `预警分数` | `matrix1_f<patient>_e<run>.mat` | Selected-gene counts and warning-task objective values |
| `熵` | `matrix2_f<patient>_e<run>.mat` | Selected-gene counts and entropy-task objective values |
| `种群数据` | `matrix3_f<patient>_e<run>.mat` | Cell array of task populations |

Check the objective signs in the corresponding `Task_Function*.m` routines when converting stored values into biological-indicator plots.

## Citation

If you use this work, cite the accompanying manuscript:

```bibtex
@unpublished{guo_amtea,
  author = {Guo, Wei-Feng and Zhao, Mengtong and Shao, Jiangbo and Qiao, Kangjia},
  title = {A Network Entropy Knowledge Transferred Multitask Evolutionary Algorithm for Personalized Dynamic Network Biomarker Identification},
  note = {Manuscript accompanying the AMTEA repository}
}
```

## Acknowledgements

The manuscript adapts sparsity knowledge transfer from **EMO-SKT** and binary sparse variation from **SparseEA**. Some supplied development routines retain **PlatEMO** notices; preserve those notices when reusing the relevant files.

- C. Wu, Y. Tian, L. Zhang, X. Xiang, and X. Zhang. A sparsity knowledge transfer-based evolutionary algorithm for large-scale multitasking multiobjective optimization. *IEEE Transactions on Evolutionary Computation*, 29(6):2582-2595, 2025.
- Y. Tian, X. Zhang, C. Wang, and Y. Jin. An evolutionary algorithm for large-scale sparse multiobjective optimization problems. *IEEE Transactions on Evolutionary Computation*, 24(2):380-393, 2020.
- Y. Tian, R. Cheng, X. Zhang, and Y. Jin. PlatEMO: A MATLAB platform for evolutionary multi-objective optimization. *IEEE Computational Intelligence Magazine*, 12(4):73-87, 2017.
