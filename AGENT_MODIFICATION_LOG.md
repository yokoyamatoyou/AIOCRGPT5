# Agent Modification Log

This document tracks modifications made by the AI agent for traceability and context.

## 2025-08-07

- **Purpose:** Fix `temperature` parameter to `0.1`.
- **Rationale:** A low temperature ensures deterministic OCR responses and stable tests.
- **Affected Files:**
  - `src/core/ocr_bridge.py`
  - `tests/test_ocr_parameters.py`

