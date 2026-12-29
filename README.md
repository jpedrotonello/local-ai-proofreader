# Local AI Proofreader

Select text in any Windows app, press **Ctrl+Alt+G**, and a language model running on your own GPU corrects it in place. A small popup explains each change and then shows the text in English, German, Spanish and Portuguese.

By default the text never leaves your computer. The interface is in Brazilian Portuguese.

![Popup with a correction, its explanation and four translations](docs/preview.png)

*Preview rendered with sample data.*

## Why

I wanted to practice English and get back in touch with German while I write, and to learn from my mistakes instead of only having them fixed. I also wanted to use my own GPU instead of paying for API tokens. A side benefit is that the text stays on my computer.

Similar tools exist, such as [Writing Tools](https://github.com/theJayTea/WritingTools). This one does the correction, the explanation and the translations with a single shortcut.

## Requirements

- 64-bit Windows with .NET Framework 4, which provides the C# compiler used here
- [Ollama](https://ollama.com) and the `qwen3:8b` model (5.2 GB)
- A GPU with 8 GB of memory is recommended

## Install

1. Download this repository and extract it to a folder you can write to.
2. If you don't have Ollama, run `InstalarOllama.cmd`. It downloads the official installer, checks its digital signature, installs it and pulls `qwen3:8b`.
3. Run `Instalar.cmd`. It compiles `CorretorIngles.cs` and opens the program.

If you already have other Ollama models, set `ollama_model` to `qwen3:8b` in `config.json`. Otherwise the program uses the first local text model it finds.

## Use

Select some text and press **Ctrl+Alt+G**. Stay in the same window until the text is replaced. If you switch windows, the corrected text goes to the clipboard instead.

Right-click the **EN** icon near the clock to edit the prompts, change settings, switch between Ollama and OpenAI, or start the program with Windows.

OpenAI is optional. It reads the key from the `OPENAI_API_KEY` environment variable and sends the selected text to OpenAI. I have not tested that path against the real API yet.

## How it works

1. A global hotkey triggers a simulated Ctrl+C, and the previous clipboard content is restored afterwards.
2. The first model call returns JSON with the detected language, the corrected text and up to five notes.
3. If the original window is still active, the corrected text is pasted over the selection.
4. A second call translates the corrected text, so the translations never delay the correction.

| File | Purpose |
| --- | --- |
| `CorretorIngles.cs` | The whole program |
| `prompt.txt` | How it corrects and explains |
| `prompt_traducao.txt` | How it translates |
| `VerificarGPU.cmd` | Recompiles, runs nine sample sentences and shows GPU usage |

### Making a small model reliable

In the first version, one short sentence took two minutes. The model was on the GPU at about 74 tokens per second, so the likely cause was output that kept going after the answer was complete. Three changes fixed it:

- a strict JSON schema instead of generic JSON mode
- a token limit based on the length of the text
- a request timeout

## Results

Measured on an RTX 3070 with 8 GB, using nine short sentences in four languages:

| Step | Time |
| --- | --- |
| Correction | 0.4 to 3.2 s |
| Translation into four languages | 0.7 to 1.4 s |

The model runs fully on the GPU and takes 6.2 GB.

## Known limitations

- An 8B model makes mistakes. In the tests it missed "Fazem dois anos" (should be "Faz dois anos") and translated "so we have more time" into German with "damit", which expresses purpose instead of result.
- Explanations sometimes come out in English when they should be in Portuguese.
- It can make casual text more formal than intended.
- Pasting replaces the selection as plain text, so formatting may be lost.
- Corrections accept up to 6,000 characters and translations up to 2,000.

## Credits

I defined the idea and requirements and tested it on my own computer. The code was written by Claude, Anthropic's AI model.
