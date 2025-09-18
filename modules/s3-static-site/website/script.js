const textarea = document.querySelector("textarea"),
voiceList = document.querySelector("select"),
speechBtn = document.querySelector("button");
status = document.querySelector(".status");

let synth = window.speechSynthesis;
let isSpeaking = false;
let currentChunkIndex = 0;
let chunks = [];
let utterance;

//Populate voice options 
function populateVoices () {
    voiceList.innerHTML = "";
    const voices = synth.getVoices();
    voices.forEach(voice => {
        const selected = voice.name === "Google US English" ? "selected" : "";
        const option = `<option value="${voice.name}" ${selected}>${voice.name} (${voice.lang})</option>`;
        voiceList.insertAdjacentHTML("beforeend", option);
    });
}

//Initial load and when voices are changed 
populateVoices();  
synth.addEventListener("voiceschanged", populateVoices);

//Function to split text
function splitText(text) {
    const sentences = text.match(/[^\.!\?]+[.!?]*/g) || [text];
    return sentences;
}

//Function to speak the current chunk
function speakChunk() {
    if (currentChunkIndex >= chunks.length) {
        isSpeaking = false;
        speechBtn.innerText = "Convert To Speech";
        status.innerText = "Status: Finished";
        currentChunkIndex = 0;
        return;
    }

    utterance = new SpeechSynthesisUtterance(chunks[currentChunkIndex]);
    const selectedVoice = synth.getVoices().find(voice => voice.name === voiceList.value);
    if (selectedVoice) utterance.voice = selectedVoice;

    status.innerText = `Status: Speaking chunk ${currentChunkIndex + 1} of ${chunks.length}`;

    utterance.onend = () => {
        if (!synth.paused) {
            currentChunkIndex++;
            speakChunk();
        }
    };
    synth.speak(utterance);
}

//Button click handler
speechBtn.addEventListener("click", () => {
    const text = textarea.value.trim();
    if (!text) return;

    if (!synth.speaking && !isSpeaking) {
        //Start new speech
        chunks = splitText(text);
        currentChunkIndex = 0;
        isSpeaking = true;
        speechBtn.innerText = "Pause Speech";
        speakChunk();
    } else if (synth.paused) {
        //Resume speech
        synth.resume();
        speechBtn.innerText = "Pause Speech";
        status.innerText = `Status: Speaking chunk ${currentChunkIndex + 1} of ${chunks.length}`;
    } else {
        //Pause speech
        synth.pause();
        speechBtn.innerText = "Resume Speech";
        status.innerText = "Status: Paused";
    }
});

