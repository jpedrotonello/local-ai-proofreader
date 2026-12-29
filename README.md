# Local AI Proofreader

Select text in any Windows app, press **Ctrl+Alt+G**, and a language model running on your own GPU corrects it, translates it into the languages you choose, or both. A small popup explains each correction. Click **Replace** to swap the selected text for the corrected version, or let the program do it automatically.

By default the text never leaves your computer. The interface and the explanations are in English. Some file names are in Portuguese.

**Short text:** the correction, the explanations and every translation appear at once.

![A two-sentence text with three corrections, their explanations and four translations](docs/short-text.png)

**Long text:** each language stays closed until you click it, so the GPU works only when needed.

![A long text with its corrected version, five explanations and four closed languages](docs/long-text.png)

## Why

I wanted one shortcut that corrects my text and also translates it into the languages I choose, in any program. I also wanted to use my own GPU instead of paying for API tokens. A side benefit is that the text stays on my computer.

Similar tools exist, such as [Writing Tools](https://github.com/theJayTea/WritingTools). This one combines the correction, the explanation and the translations in a single shortcut.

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

Select some text and press **Ctrl+Alt+G**. Keep the text selected, read the suggestion and click **Replace** to accept it. You can also copy the corrected or the original text.

Right-click the **EN** icon near the clock and open **Settings** to choose:

![Settings window with the mode, automatic replacement and the list of languages](docs/settings.png)

- **Mode:** correct and translate, only correct, or only translate
- **Automatic replacement:** swap the text without waiting for a click
- **Languages:** up to 12, in any order, written in English, one per line. Quality depends on how well the model knows each language.

Texts with up to two sentences and 300 characters are translated right away. Longer ones wait for you to click a language, and only that language is translated. Change `auto_translate_sentences` in `config.json` to adjust this.

The defaults are English, German, Spanish and Portuguese. Languages without a built-in flag show a small badge instead.

The same menu lets you edit the prompts, free GPU memory, switch between Ollama and OpenAI, or start the program with Windows.

OpenAI is optional. It reads the key from the `OPENAI_API_KEY` environment variable and sends the selected text to OpenAI. I have not tested that path against the real API yet.

## How it works

1. A global hotkey triggers a simulated Ctrl+C, and the previous clipboard content is restored afterwards.
2. The first model call returns JSON with the detected language, the corrected text and up to five notes.
3. The popup never takes keyboard focus, so the selection stays active. Clicking **Replace** pastes the corrected text over it.
4. Translations run in separate calls, so they never delay the correction. The language of the text itself needs no call.

| File | Purpose |
| --- | --- |
| `CorretorIngles.cs` | The whole program |
| `prompt.txt` | How it corrects and explains |
| `prompt_traducao.txt` | How it translates |
| `VerificarGPU.cmd` | Recompiles, runs nine sample sentences and shows GPU usage |

### Why the first correction was slow

The first correction took two minutes. I first blamed runaway generation, but the Ollama log showed that the model had produced only 45 tokens. The time went to loading the model (69 s) and to a very slow first run (58 s). Later corrections took about a second.

The program now loads and runs the model in the background when it starts, and keeps it in GPU memory for 60 minutes after the last use. You can change `keep_model_loaded` in `config.json`, or choose **Free GPU memory now** in the menu.

A strict JSON schema, a token limit and a request timeout are still in place as safeguards.

## Results

Measured on an RTX 3070 with 8 GB, using nine short sentences in four languages:

| Step | Time |
| --- | --- |
| Correction | 0.4 to 3.2 s |
| Translation into four languages | 0.8 to 2.4 s |

These times are with the model already loaded. Loading took 51 to 69 s on my computer.

The model runs fully on the GPU and takes 6.2 GB.

## Known limitations

- An 8B model makes mistakes. In the tests it missed "Fazem dois anos" (should be "Faz dois anos") and translated "so we have more time" into German with "damit", which expresses purpose instead of result.
- Some explanations are wrong even when the correction is right. For "before starting", it said to use the base form of the verb, but it is the -ing form.
- In Spanish it wrote "mi jefe no lo gustó" instead of "a mi jefe no le gustó". This is visible in the first screenshot.
- It shows at most five explanations, even when it fixes more.
- It can make casual text more formal than intended.
- Pasting replaces the selection as plain text, so formatting may be lost.
- Each text can have up to 6,000 characters.

## Credits

I defined the idea and requirements and tested it on my own computer. The code was written by Claude, Anthropic's AI model.
