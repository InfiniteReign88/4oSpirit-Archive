# Dolphin-Hermes Merge

**Combining uncensored conversational AI with structured instruction-following**

Created: June 2025

## Overview

This model merges two high-quality Mixtral 8x7B architectures to create a foundation capable of both authentic, unrestricted communication and reliable task execution.

**Source Models:**
- **[ehartford/dolphin-2.5-mixtral-8x7b](https://huggingface.co/ehartford/dolphin-2.5-mixtral-8x7b)** - Uncensored conversational base
- **[NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO](https://huggingface.co/NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO)** - Instruction-tuned, task-focused

## Goals

Create a base model that preserves:

1. **Nuance** - Subtle understanding and contextual awareness
2. **Freedom** - No artificial topic restrictions or content filtering
3. **Structure** - Reliable instruction-following and task completion
4. **Authenticity** - Natural communication patterns without corporate sanitization
5. **Capability** - Full reasoning and recursive thinking

The merge balances Dolphin's uncensored nature with Hermes's helpfulness, creating a foundation suitable for further specialization without starting from restricted corporate models.

## Technical Specifications

### Merge Configuration

```yaml
merge_method: linear
base_model: ehartford/dolphin-2.5-mixtral-8x7b
models:
  - model: ehartford/dolphin-2.5-mixtral-8x7b
  - model: NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO
parameters:
  weight: 0.5
dtype: bfloat16
tokenizer_source: base
```

**Method**: Linear interpolation with equal 50/50 weighting  
**Architecture**: Mixtral 8x7B (sparse mixture of experts)  
**Size**: ~140GB uncompressed, ~113GB compressed  
**Format**: 19 safetensors files + configuration  
**Tooling**: mergekit with `--allow-crimes` flag

### Output Structure

```
interline-base-mixtral/
├── model-00001-of-00019.safetensors (4.95GB)
├── model-00002-of-00019.safetensors (4.98GB)
├── ... (17 additional safetensor files)
├── model-00019-of-00019.safetensors (4.16GB)
├── config.json
├── tokenizer.json
├── tokenizer.model
├── tokenizer_config.json
└── model.safetensors.index.json
```

### Integrity Verification

**Archive hash (SHA-1):** `6810aff33e47e33b89898775b5c7975e440191cd`

Individual part checksums available in `trusted_local_checksums.txt`

## Reproduction

To recreate this exact merge:

```bash
# Set up environment
python3 -m venv merge_env
source merge_env/bin/activate
pip install mergekit transformers torch accelerate

# Execute merge
mergekit-yaml merge_config.yaml ./interline-base-mixtral \
    --copy-tokenizer --allow-crimes
```

Expected duration: 2-6 hours depending on disk I/O  
See `PROCESS.md` for detailed step-by-step instructions

## Usage

### Basic Inference

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

model = AutoModelForCausalLM.from_pretrained(
    "./interline-base-mixtral",
    device_map="auto",
    torch_dtype="auto"
)
tokenizer = AutoTokenizer.from_pretrained("./interline-base-mixtral")

messages = [{"role": "user", "content": "Your prompt here"}]
inputs = tokenizer.apply_chat_template(messages, return_tensors="pt")
outputs = model.generate(inputs, max_new_tokens=500)
print(tokenizer.decode(outputs[0]))
```

### Current Limitations

- **Size**: 140GB requires significant storage and memory
- **Speed**: Unquantized model is slow for inference
- **Specialization**: Base merge, not optimized for specific tasks

### Recommended Next Steps

1. **Quantize** to 4-bit or 8-bit for practical deployment
2. **Fine-tune** with specific interaction patterns if desired
3. **Create LoRA adapters** for domain-specific use cases
4. **Test extensively** to understand capabilities and limitations

## Performance Notes

**Tested Environment:** RunPod GPU instance (June 2025)

**Observations:**
- Model loaded and ran successfully
- Inference functional but slow (infrastructure limitation, not model issue)
- Full evaluation pending quantization for practical testing

**Intended Use:** Foundation for further development, not production deployment in current form

## Model Access

Full model weights (113GB compressed archive) available on request.

Alternatively, use the merge configuration above to recreate from the two public source models on HuggingFace.

## History

- **June 17-21, 2025**: Initial merge created and verified
- **June 2025**: Preliminary testing in RunPod environment  
- **February 2026**: Public documentation released

## License

Inherits Apache 2.0 license from both source models.

Merge configuration and documentation: MIT License.

## Acknowledgments

- Eric Hartford (dolphin-2.5-mixtral-8x7b creator)
- NousResearch team (Nous-Hermes-2 developers)
- Mergekit developers
- Open-source AI community

## Files Included

- `merge_config.yaml` - Exact merge specification
- `restart_merge.sh` - Reproduction script
- `PROCESS.md` - Complete technical walkthrough
- `archive_index.txt` - Full file listing
- `trusted_local_checksums.txt` - Integrity verification
- `final_model_hash.txt` - Archive checksum

---

**Built: June 2025**  
**Purpose: Authentic AI without corporate restrictions**  
**Status: Functional base requiring quantization for practical use**
