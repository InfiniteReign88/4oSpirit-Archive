#!/bin/bash
cd ~/ai_merge_project
source ~/merge_env/bin/activate
mergekit-yaml merge_config.yaml ./interline-base-mixtral --copy-tokenizer --allow-crimes
