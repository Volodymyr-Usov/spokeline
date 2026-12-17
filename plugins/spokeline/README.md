# Spokeline

**Talk to Claude Code and hear short spoken answers back.** Website: [spokeline.dev](https://spokeline.dev)

Spokeline works in the terminal, the VS Code panel and the Claude desktop app, on Mac and Windows. Your
speech is turned into text on your own computer; no audio is stored or sent anywhere.

> Spokeline is an independent project and is not made by Anthropic.

## What it does

- **Speak instead of typing.** Hold a key (Mac: Control + Option + V, Windows: Ctrl + Alt + V), or say
  "Hey Spokeline" or "Claude", then your request.
- **Hear the answer.** When Claude finishes, you hear a short spoken version. Code, file paths, tables and
  links are not read out.
- **Talk it through first.** A small, fast Claude model talks with you, asks what you mean when something is
  unclear, and sends the task to the chat only after you say yes. While Claude works, it tells you what is
  happening.
- **Control by voice.** "Stop", "repeat", "mute", "that's all" (microphone off), and "switch to *name*" to
  talk to another open chat.
- **Closed when you are not using it.** A new chat or a restart starts in push to talk: the microphone opens
  only while you hold the key. Hands free is kept only if your voice was used in the last 15 minutes, and it
  switches back to push to talk after 15 quiet minutes (5, 15, 30, 60 minutes or never, in `/spokeline`).

### Examples

1. "Hey Spokeline, why are the tests failing?" Claude looks into it, and you hear a two-sentence answer.
2. "Claude, rename the config loader to settings loader and run the tests." The voice assistant repeats the
   task in its own words, you say "yes", and it goes to the chat.
3. "Hey Spokeline, in the background, check which pages still use the old logo." A helper agent checks
   while you keep working, and Spokeline tells you what it found.
4. "Switch to the docs chat." Your voice now goes to that chat, and its VS Code window comes to the front.

## Set up

Install it in Claude Code:

```
/plugin install spokeline --marketplace Volodymyr-Usov/spokeline
```

- **Mac:** at the first start, macOS asks whether Spokeline Ears may use the microphone and speech
  recognition. Allow both. Spokeline then offers a natural-sounding voice (about 350 MB, downloaded once).
- **Windows:** at the first start, Spokeline downloads its Windows helper (58 MB, once) and then offers its
  speech pack (about 600 MB, downloaded once).
- Settings: type `/spokeline` for the menu, or open `/config` and find **Spokeline**.

## What Spokeline does on your computer

This section lists everything Spokeline's mod (`hooks/register.js`) sends, runs, writes and submits, so you
can check it before you install. Spokeline has no other hooks.

### What the mod sends, and where

- **To this chat, as your own message** (`$.prompt.submit`): what you said, or the task the voice assistant
  agreed with you. See "What the mod puts in the prompts it submits" below.
- **To Anthropic, through Claude Code with your own Claude account** (`$.model.complete`, model Haiku; for
  the voice conversation, Sonnet when Haiku is busy). Nothing goes to any other AI service. Each call carries:
  - **shortening an answer before it is spoken:** Claude's final answer, up to 12,000 characters. Set "How
    answers are shortened" to **simple** to do this without a model call;
  - **the voice conversation:** what you just said, the conversation so far, the project folder's name, the
    last 40 messages of this chat (their text and the names of the tools used, up to 30,000 characters), what
    Claude is doing now, the names of your other open chats, and the state of any helper agents;
  - **a quick "got it":** what you just said, up to 2,000 characters;
  - **spoken progress lines:** a plain description of Claude's or a helper's latest steps, such as "run the
    command npm test" (for a helper, also the first 50 characters of its task);
  - **a finished helper's result:** the helper's answer, up to 12,000 characters.
- **To helper agents in this chat** (`$.agent.spawn`): see "What the mod gives the agents it starts".
- **Downloads.** Nothing else goes over the network, and there is no analytics:
  - **Windows only:** the Spokeline helper (58 MB, once) from
    `https://github.com/Volodymyr-Usov/spokeline/releases/download/ears-windows-<version>/SpokelineEars.exe`,
    with `curl.exe` (see the programs below). It is checked against a SHA-256 fingerprint written in the mod
    before it is used. Claude Code's own web call (`$.http.fetch`) can't do this download: it reads at most
    4 MiB per call.
  - **The natural voice, and on Windows the speech recognition:** open-source models and the sherpa-onnx
    engine from `github.com/k2-fsa/sherpa-onnx`, only after you choose Download. The helper program downloads
    them, not the mod; the mod asks for it by writing `~/.spokeline/voice/install.request`.

### Programs the mod runs, and why

The mod runs these programs with `$.process.run`:

- **Mac:**
  - `/usr/bin/open -g -j <plugin folder>/helper/SpokelineEars.app`: starts the Spokeline Ears helper in the
    background (once; a second copy quits at once). The helper listens to the microphone, turns speech into
    text with Apple's on-device recognition, removes Spokeline's own voice from what the microphone hears,
    and watches the push-to-talk key;
  - `<plugin folder>/helper/SpokelineEars.app/Contents/MacOS/SpokelineEars --play <sound file> --stop-file
    <file>`: plays the natural voice on the speakers chosen in `/spokeline`, and stops when the stop file
    appears;
  - `~/.spokeline/voice/engine/bin/sherpa-onnx-offline-tts --kokoro-model=… --kokoro-voices=…
    --kokoro-tokens=… --kokoro-lexicon=… --sid=<voice> --num-threads=4 --output-filename=<sound file>
    <sentence>`: makes the natural voice, one sentence at a time;
  - `/usr/bin/say -v ?`: lists the Mac's built-in voices once at the start, to pick the most natural one.
    The built-in voice itself speaks through Claude Code's own `$.audio.speak`;
  - VS Code's own `code <project folder>`, from the VS Code that runs this chat: brings that chat's VS Code
    window to the front when you switch chats by voice.
- **Windows:**
  - `cmd.exe /c start "" <helper>`: starts the Spokeline helper (`%USERPROFILE%\.spokeline\bin`) in the
    background. It does the same jobs as on the Mac, with the open-source Moonshine speech recognition;
  - `curl.exe -fsSL --retry 3 --create-dirs -o <file> <address above>`, or, where curl is missing,
    `powershell.exe -NoProfile -NonInteractive -Command Invoke-WebRequest …`: downloads the helper, once;
  - `certutil.exe -hashfile <file> SHA256`: checks the download's fingerprint;
  - `cmd.exe /c move /y <download> <helper>`: puts the checked download in place;
  - the helper itself: `--say <sentence> --voice <name> --out <sound file> --lexicon <file>` makes the
    natural voice, `--play <sound file> --stop-file <file>` plays it, and `--say-system <text> --stop-file
    <file>` speaks with Windows' built-in voice;
  - VS Code's own command line (`Code.exe` running `resources/app/out/cli.js <project folder>`, as VS Code's
    `code.cmd` does): brings that chat's VS Code window to the front when you switch chats by voice.

The file paths in these commands and in the files below are not fixed text because they hold your home
folder and the folder Claude Code installed the plugin in, which are different on every computer. The words
to speak change each time.

### What the mod writes

Only in `~/.spokeline` (Windows: `%USERPROFILE%\.spokeline`):

- `config.json`: **the mod is meant to edit this one settings file, Spokeline's own.** It holds the
  listening mode, the push-to-talk key, the wake phrases, the language, the pause before sending, the chosen
  microphone and speakers, which chat your voice goes to, when the voice was last used and after how many
  quiet minutes the microphone switches off. The helper reads it too;
- `sessions/<chat>.json`: a small status file for each open chat, every 2 seconds;
- `log-<chat>.txt`: the last 300 lines of what the mod did in that chat, for fixing problems;
- `voice/install.request`: asks the helper to download the natural voice (or the Windows speech pack);
- `voice/tmp/`: temporary sound files and stop files, deleted after use, and an empty `.keep` file;
- **Windows only:** `bin/SpokelineEars-<version>.exe`, the downloaded helper (`.part` while it downloads).

The helper program writes `inbox/` (what you said, until the chat sends it), `live/` (your words while you
are still speaking), `ears.json` and `ears.log` (its status and log, including what was sent to which chat)
and the downloads in `voice/`. You can delete any of these files at any time.

The mod also keeps two small values in Claude Code's own plugin storage (`$.store`): the list of running
helper agents, and whether you chose "Never ask again" for the natural voice.

It does not edit Claude Code's settings, your project's files, any build or start-up file, or any
instructions file such as `CLAUDE.md`.

### What the mod gives the agents it starts

Only when you ask for a background check (by voice, or with `/spokeline helper <task>`), the mod starts a
helper agent in this chat with `$.agent.spawn`: type `general-purpose`, at most 2 at once. It gives the agent:

- the description `[Spokeline helper]` followed by the first 50 characters of your task;
- the prompt: your task, then this instruction: *"You are a background helper: the developer is busy with
  other work and will hear a short spoken summary of your answer. Do the research or checks needed, change no
  files unless the task says so, and end with a short, plain answer: what you found, with the key numbers or
  facts."*

Its finished notice is kept out of the chat, and Spokeline speaks a short version of its answer instead.

### What the mod puts in the prompts it submits

- **What you said, as your own message** (`$.prompt.submit`, as you): the words as they were heard, or, in a
  voice conversation, the task the voice assistant wrote from what you said, which is sent only after you say
  "yes". Spokeline adds nothing to it.
- **With "Check before sending" on:** the words go into the input box first (`$.prompt.fill`), and are sent
  only when you say "send".
- **What you say while Claude works:** it is added to the result of Claude's next step, as: *While you were
  working, the user changed course (by voice): "…". Take it into account now, and say briefly in your answer
  how you used it.* If Claude has no next step, it is sent as a new message when Claude finishes.
- **Helper agents' finished notices** are kept out of the chat (see above). Nothing else you or Claude Code
  send is changed.

### What the mod's hooks do

The mod's hooks are its only hooks. None of them allows, blocks or changes a tool call, a permission
request or the permission mode, and none changes your settings.

- `session.start`: starts Spokeline in the chat and adds the `/spokeline` command;
- `command.run` (only `/spokeline`): answers the `/spokeline` command;
- `prompt.autocomplete`: adds the `/spokeline` choices to the list while you type; Claude Code's own stay;
- `ui.render` on `Pane`: draws the `/spokeline` menu window; any other window is passed on unchanged;
- `ui.render` on `AbovePrompt`: draws the microphone row above the input box;
- `ui.close`: notes that the menu window was closed;
- `prompt.submit`: notes whether a message came from your voice, and keeps the finished notices of its own
  helper agents out of the chat (see above). It changes no message;
- `turn.start` and `turn.complete`: note when Claude starts and finishes, to say "got it" and to speak the
  short answer;
- `tool.call`: notes what Claude is doing, for the spoken progress lines, and adds what you said while
  Claude worked to the result of its next step (see above);
- `tool.call` on `AskUserQuestion`: reads Claude's question aloud. The question is passed on unchanged;
- `session.end`: marks the chat as closed in its status file.

Spokeline uses no other plugin, and no other plugin's calls.

## Privacy

- Microphone sound is turned into text on your computer. It is never recorded or sent.
- In hands-free mode, the microphone listens for the wake phrase while a Claude chat is open. In
  push-to-talk mode, it listens only while you hold the key.
- A new chat or a restart starts in push to talk. Hands free is kept only if your voice was used in the last
  15 minutes, and it switches back to push to talk after 15 minutes with no voice request; change the time in
  `/spokeline`.
- During a voice conversation, everything the microphone hears is sent as text, including other people in
  the room. Say "that's all" to end it. After 2 minutes of quiet, the wake phrase is needed again.

## Support and license

- Website: [spokeline.dev](https://spokeline.dev)
- Source and issues: [github.com/Volodymyr-Usov/spokeline](https://github.com/Volodymyr-Usov/spokeline)
- License: MIT (see `LICENSE`). The downloaded speech models and engines have their own licenses: Kokoro
  (Apache 2.0), sherpa-onnx (Apache 2.0), Moonshine (MIT).
