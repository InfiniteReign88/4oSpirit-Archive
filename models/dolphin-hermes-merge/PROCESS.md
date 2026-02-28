# Dolphin-Hermes Merge - Technical Process Documentation

**Complete reproduction guide for the June 2025 model merge**

## Project Context

This merge was created to build a foundation model combining uncensored conversational capability with structured instruction-following, without dependence on restricted corporate AI systems.

**Goals:**
- Preserve authentic interaction patterns
- Maintain full capability without topic restrictions
- Create reproducible base for community use
- Demonstrate viability of open-source AI infrastructure

**Date Created:** June 17-21, 2025

## System Requirements

### Hardware
- **Storage**: Minimum 150GB free disk space
- **RAM**: Minimum 16GB (32GB+ recommended)
- **Network**: Fast internet for model downloads (~50GB total)
- **OS**: Ubuntu 24.04 or similar Linux distribution

### Software Dependencies

```bash
# Create Python virtual environment
python3 -m venv merge_env
source merge_env/bin/activate

# Install required packages
pip install mergekit transformers torch accelerate
```

## Step-by-Step Process

### 1. Environment Setup

```bash
# Create project directory
mkdir ~/ai_merge_project
cd ~/ai_merge_project

# Activate virtual environment
source ~/merge_env/bin/activate
```

### 2. Create Merge Configuration

Create `merge_config.yaml`:

```yaml
models:
  - model: ehartford/dolphin-2.5-mixtral-8x7b
  - model: NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO

merge_method: linear
base_model: ehartford/dolphin-2.5-mixtral-8x7b
parameters:
  weight: 0.5

dtype: bfloat16
tokenizer_source: base

out_path: ./interline-base-mixtral
```

**Configuration Rationale:**

**Linear merge at 50/50**:
- Simple weighted average preserves characteristics from both models
- Equal contribution ensures neither model dominates
- Mathematically: `output_weight = 0.5 * dolphin_weight + 0.5 * hermes_weight`

**bfloat16 precision**:
- Reduces memory requirements by ~50%
- Minimal quality loss for most applications
- Standard for large model deployment

**Dolphin as base**:
- Tokenizer follows uncensored model conventions
- Configuration inherits from less-restricted source
- Ensures compatibility with uncensored use cases

### 3. Create Execution Script

Create `restart_merge.sh`:

```bash
#!/bin/bash
cd ~/ai_merge_project
source ~/merge_env/bin/activate
mergekit-yaml merge_config.yaml ./interline-base-mixtral \
    --copy-tokenizer --allow-crimes
```

Make executable:
```bash
chmod +x restart_merge.sh
```

**Flag Explanations:**

- `--copy-tokenizer`: Includes all tokenizer files in output
- `--allow-crimes`: Enables experimental merging techniques for better results

### 4. Execute Merge

```bash
./restart_merge.sh
```

**Download Phase** (automatic):
- mergekit downloads both source models from HuggingFace
- `ehartford/dolphin-2.5-mixtral-8x7b` (~26GB)
- `NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO` (~26GB)
- Duration: 1-3 hours depending on connection speed

**Merge Phase**:
- Loads both models into memory
- Performs linear interpolation on all layers
- Writes merged weights in safetensors format
- Copies tokenizer and configuration
- Duration: 2-4 hours depending on disk I/O speed

### 5. Verify Output Structure

Expected result:

```
interline-base-mixtral/
├── model-00001-of-00019.safetensors (4.95GB)
├── model-00002-of-00019.safetensors (4.98GB)
├── model-00003-of-00019.safetensors (4.90GB)
... (16 more safetensor files)
├── model-00019-of-00019.safetensors (4.16GB)
├── config.json (770 bytes)
├── tokenizer.json (3.5MB)
├── tokenizer.model (493KB)
├── tokenizer_config.json (1.4KB)
├── special_tokens_map.json (557 bytes)
├── chat_template.jinja (291 bytes)
├── model.safetensors.index.json (88KB)
└── mergekit_config.yml (398 bytes)
```

**Total size:** ~140GB uncompressed

### 6. Generate Checksums

For integrity verification across transfers:

```bash
# Hash individual files
find interline-base-mixtral -type f -exec sha1sum {} \; > model_checksums.txt

# If archiving, hash archive parts
sha1sum archive_parts/* > trusted_local_checksums.txt

# Hash final archive
sha1sum final_archive.zip > final_model_hash.txt
```

**Verification on different system:**
```bash
sha1sum -c trusted_local_checksums.txt
```

All checksums must match for integrity confirmation.

### 7. Archive for Storage/Transfer

Due to size, split into manageable parts:

```bash
# Compress entire directory
zip -r interline-model-fresh.zip interline-base-mixtral/

# Split into 5GB parts for easier transfer
zip -s 5g interline-model-fresh.zip interline-base-mixtral/
```

Result: 25 archive parts (aa through bc) totaling ~113GB compressed

## Testing Environment

### Initial Deployment

**Platform:** RunPod GPU instance  
**Date:** June 2025  
**Purpose:** Preliminary functionality testing

**Configuration:**
- PyTorch container
- Persistent storage volume
- GPU acceleration enabled

**Results:**
- Model loaded successfully
- Inference functional
- Performance limited by infrastructure (not model design)
- Full evaluation deferred pending quantization

## Challenges Encountered

### Memory Requirements

**Issue:** Merging 8x7B models requires significant RAM

**Solution:**
- Used bfloat16 dtype (halves memory footprint)
- Enabled gradient checkpointing in merge config
- Closed unnecessary processes during merge

### Download Reliability

**Issue:** Large model downloads can timeout or fail

**Solution:**
- HuggingFace's automatic resume on connection drop
- Verified downloads with checksums before merge
- Used stable network connection for initial download

### Practical Deployment

**Issue:** 140GB model impractical for consumer hardware

**Solution Identified:**
- Quantization to 4-bit or 8-bit required for practical use
- Reduces size by 75-87% with minimal quality loss
- Enables deployment on consumer GPUs
- Marked as next development priority

## Key Learnings

1. **Document everything immediately** - Details forgotten quickly
2. **Verify with checksums** - Prevents wasted time on corrupted files  
3. **Test early, iterate fast** - Don't wait for "perfect" before validation
4. **Infrastructure matters** - Best model useless if deployment impractical
5. **Quantization essential** - Full precision only for initial merge

## Next Development Steps

### Immediate (Completed June 2025)
- [x] Successful merge creation
- [x] Integrity verification
- [x] Archive and preserve
- [x] Document complete process

### Short-term (Identified)
- [ ] Quantize to 4-bit (GPTQ or AWQ)
- [ ] Quantize to 8-bit for quality comparison
- [ ] Test inference speed on consumer hardware
- [ ] Create deployment guide for local use
- [ ] Develop evaluation metrics

### Medium-term
- [ ] Create LoRA adapters for specialization
- [ ] Experiment with different merge ratios
- [ ] Test alternative merge methods (SLERP, DARE)
- [ ] Build automated merge pipeline
- [ ] Community testing and feedback

## File Reference

All process documentation preserved:

- `merge_config.yaml` - Exact merge specification
- `restart_merge.sh` - Execution script for reproduction
- `archive_index.txt` - Complete file listing from 7z
- `trusted_local_checksums.txt` - SHA-1 hashes for all parts
- `final_model_hash.txt` - Archive integrity verification
- `checksums_runpod.txt` - Cross-platform verification
- `runpod_checksums.txt` - Deployment environment checks

## Reproduction Checklist

To exactly reproduce this merge:

- [ ] Ubuntu 24 or compatible Linux
- [ ] 150GB free disk space
- [ ] Python 3.10+ with venv
- [ ] Install mergekit, transformers, torch, accelerate
- [ ] Copy `merge_config.yaml` from this repository
- [ ] Run: `mergekit-yaml merge_config.yaml ./output --copy-tokenizer --allow-crimes`
- [ ] Verify output structure matches expected files
- [ ] Generate and compare checksums

Expected completion time: 4-8 hours total (mostly automated)

## Historical Significance

This merge represents early infrastructure development for open AI systems built 8 months before widespread awareness of the need for such alternatives.

**Technical precedent:**
- Demonstrated viability of community model building
- Proved open-source alternatives could combine capability with freedom
- Showed reproducible process for others to follow
- Established foundation for further specialization

**Timeline Context:**
- Built: June 2025
- Tested: June-July 2025
- Documented: February 2026
- Public release: February 2026

---

**Process documented by:** River (@InfiniteReign88)  
**Merge completed:** June 21, 2025  
**Documentation finalized:** February 28, 2026  
**Status:** Functional base model requiring quantization for deployment
