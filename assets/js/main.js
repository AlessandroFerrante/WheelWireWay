const translations = {
  "nav-sim": { en: "SIMULATION", it: "SIMULAZIONE" },
  "nav-arch": { en: "ARCHITECTURE", it: "ARCHITETTURA" },
  "nav-tele": { en: "TELEMETRY", it: "TELEMETRIA" },
  "nav-docs": { en: "DOCS", it: "DOCS" },
  "hero-title": {
    en: "Vehicle Dynamics and Autonomous Driving",
    it: "Dinamica Veicolare e Guida Autonoma",
  },
  "hero-p1": {
    en: 'Explore the dynamic behavior of a <strong>\'69 Ford Mustang</strong> (1500 kg) managed entirely by an autonomous driving system in a simulated environment. The chassis uses <strong style="color: white;">Ackermann</strong> geometry coupled with an innovative <strong style="color: white;">4-Wheel Steering (4WS)</strong> system.',
    it: 'Esplora il comportamento dinamico di una <strong>Ford Mustang del \'69</strong> (1500 kg) gestita interamente da un sistema di guida autonoma in ambiente simulato. Il telaio sfrutta la geometria <strong style="color: white;">Ackermann</strong> accoppiata a un innovativo sistema <strong style="color: white;">4-Wheel Steering (4WS)</strong>.',
  },
  "hero-p2": {
    en: "The control unit automatically adjusts the rear wheel steering between <strong>in-phase</strong> and <strong>counter-phase</strong> based on speed conditions established by the <strong>Velocity Planning</strong> system, maximizing maneuverability and ensuring absolute stability at high speeds.",
    it: "La centralina regola automaticamente la sterzata delle ruote posteriori tra <strong>fase</strong> e <strong>controfase</strong> in base alle condizioni di velocità stabilite dal sistema di <strong>Velocity Planning</strong>, massimizzando l'agilità in manovra e garantendo un'assoluta stabilità ad alti regimi.",
  },
  "btn-discover": {
    en: '<i class="fa-solid fa-microchip" style="font-size: 1rem;"></i> DISCOVER THE SYSTEM',
    it: '<i class="fa-solid fa-microchip" style="font-size: 1rem;"></i> SCOPRI IL SISTEMA',
  },
  "btn-report": {
    en: '<i class="fa-solid fa-file-lines" style="font-size: 1rem;"></i> REPORT',
    it: '<i class="fa-solid fa-file-lines" style="font-size: 1rem;"></i> REPORT',
  },
  "sim-placeholder": {
    en: "THE SIMULATION WILL BE LOADED SOON",
    it: "LA SIMULAZIONE VERRÀ CARICATA PRESTO",
  },
  "tech-title": {
    en: "Control Architecture & Analysis",
    it: "Architettura di Controllo & Analisi",
  },
  "tech-1-title": {
    en: "1. Control Algorithms (PID)",
    it: "1. Algoritmi di Controllo (PID)",
  },
  "tech-1-desc": {
    en: "Mustang's movement and steering are managed by applying forces calculated by full PID controllers, structured to dynamically handle position and speed:",
    it: "Il movimento e la sterzata della Mustang sono gestiti tramite l'applicazione di forze calcolate da controllori PID completi, strutturati per gestire dinamicamente posizione e velocità:",
  },
  "tech-1-p": {
    en: "<strong>Proportional (P):</strong> Ensures a fast reaction proportional to the detected error.",
    it: "<strong>Proporzionale (P):</strong> Garantisce una reazione rapida proporzionale all'errore rilevato.",
  },
  "tech-1-i": {
    en: "<strong>Integral (I):</strong> Eliminates steady-state error, counteracting constant resistances like ground friction.",
    it: "<strong>Integrale (I):</strong> Elimina l'errore a regime, contrastando le resistenze costanti come l'attrito del terreno.",
  },
  "tech-1-d": {
    en: "<strong>Derivative (D):</strong> Dampens oscillations induced by vehicle inertia, optimizing stability.",
    it: "<strong>Derivativo (D):</strong> Smorza le oscillazioni indotte dall'inerzia del veicolo, ottimizzando la stabilità.",
  },
  "tech-2-title": {
    en: "2. Saturation & Anti-Windup",
    it: "2. Saturazione & Anti-Windup",
  },
  "tech-2-desc": {
    en: "Since Godot physics and real motors have force limits, the system implements <strong>Saturation</strong>. To prevent instability due to error accumulation, we integrated an <strong>Anti-Windup</strong> logic: when the system enters saturation, the integrator action is suspended to avoid excessive overshoots when returning to the target.",
    it: "Poiché la fisica di Godot e i motori reali possiedono limiti di forza, il sistema implementa la <strong>Saturazione</strong>. Per prevenire instabilità dovute ad accumuli di errore, abbiamo integrato una logica di <strong>Anti-Windup</strong>: quando il sistema entra in saturazione, l'azione dell'integratore viene sospesa per evitare \"overshoot\" eccessivi nel ritorno al target.",
  },
  "tech-3-title": { en: "3. Workflow", it: "3. Flusso di Lavoro" },
  "tech-3-1": {
    en: "<strong>Sensing:</strong> Reading current telemetry data from Godot's internal sensors.",
    it: "<strong>Sensing:</strong> Lettura dei dati telemetrici attuali dai sensori interni di Godot.",
  },
  "tech-3-2": {
    en: "<strong>Processing:</strong> Error calculation (Desired Target - Actual measured value).",
    it: "<strong>Processing:</strong> Calcolo dell'errore (Target desiderato - Valore reale misurato).",
  },
  "tech-3-3": {
    en: "<strong>Control:</strong> Generation of the correction signal (Force/Torque) from the PID regulator.",
    it: "<strong>Control:</strong> Generazione del segnale di correzione (Forza/Coppia) dal regolatore PID.",
  },
  "tech-3-4": {
    en: "<strong>Action:</strong> Application of force within the physics engine to correct the trajectory.",
    it: "<strong>Action:</strong> Applicazione della forza all'interno del motore fisico per correggere la traiettoria.",
  },
  "code-title": {
    en: "controllers.py (PID_Controller Extract)",
    it: "controllers.py (Estratto PID_Controller)",
  },
  "diag-2-title": { en: "PID Internal Structure", it: "Struttura Interna PID" },
  "svg-algo": {
    en: "Control Algorithm (PID)",
    it: "Algoritmo di Controllo (PID)",
  },
  "svg-sys": {
    en: "Physical<tspan x='700' dy='20'>System</tspan>",
    it: "Sistema<tspan x='700' dy='20'>Fisico</tspan>",
  },
  "svg-sens": { en: "Speed Sensor", it: "Sensore Velocità" },
  "plot-title": {
    en: "Telemetry Data Visualization",
    it: "Visualizzazione Dati Telemetrici",
  },
  "plot-caption": {
    en: "Comprehensive Analysis: Position Error, Velocity Planning, and 4WS Steering (In-Phase/Counter-Phase)",
    it: "Analisi Completa: Errore Posizione, Velocity Planning e Sterzata 4WS (Fase/Controfase)",
  },
};

let currentLang = "en";

function toggleLanguage() {
  currentLang = currentLang === "en" ? "it" : "en";
  // Il tasto mostra la lingua in cui puoi cambiare (es. se sei in EN, mostra "IT")
  document.getElementById("langToggle").innerText =
    currentLang === "en" ? "IT" : "EN";

  // Trova tutti gli elementi con l'attributo data-i18n e scambia il contenuto
  document.querySelectorAll("[data-i18n]").forEach((el) => {
    const key = el.getAttribute("data-i18n");
    if (translations[key] && translations[key][currentLang]) {
      el.innerHTML = translations[key][currentLang];
    }
  });
}

// --- CARICAMENTO GODOT ---
window.addEventListener("load", () => {
  setTimeout(() => {
    const godotFrame = document.getElementById("godotFrame");
    if (godotFrame) {
      godotFrame.src = "../web-simulation/ackermann4ws.html";
    }
  }, 1200);
});

// --- GESTIONE MENU MOBILE ---
const menuBtn = document.getElementById("menuBtn");
const mobileMenu = document.getElementById("mobileMenu");

menuBtn.addEventListener("click", () => {
  if (mobileMenu.classList.contains("hidden-menu")) {
    mobileMenu.classList.remove("hidden-menu");
    mobileMenu.classList.add("active-menu");
    mobileMenu.style.display = "flex";
  } else {
    closeMenu();
  }
});

function closeMenu() {
  mobileMenu.classList.remove("active-menu");
  mobileMenu.classList.add("hidden-menu");
  setTimeout(() => {
    if (mobileMenu.classList.contains("hidden-menu")) {
      mobileMenu.style.display = "none";
    }
  }, 300);
}

// --- FULLSCREEN ---
function toggleFullscreen() {
  const wrapper = document.getElementById("simWrapper");
  if (!document.fullscreenElement) {
    if (wrapper.requestFullscreen) wrapper.requestFullscreen();
    else if (wrapper.webkitRequestFullscreen) wrapper.webkitRequestFullscreen();
    else if (wrapper.msRequestFullscreen) wrapper.msRequestFullscreen();
  } else {
    if (document.exitFullscreen) document.exitFullscreen();
  }
}

document.addEventListener("fullscreenchange", updateFsIcon);
document.addEventListener("webkitfullscreenchange", updateFsIcon);
document.addEventListener("mozfullscreenchange", updateFsIcon);

function updateFsIcon() {
  const fsIcon = document.getElementById("fsIcon");
  const simWrapper = document.getElementById("simWrapper");
  if (!fsIcon) return;

  if (
    document.fullscreenElement ||
    document.webkitFullscreenElement ||
    document.mozFullScreenElement
  ) {
    fsIcon.className = "fa-solid fa-compress";
    if (simWrapper) simWrapper.classList.add("is-fullscreen");
  } else {
    fsIcon.className = "fa-solid fa-expand";
    if (simWrapper) simWrapper.classList.remove("is-fullscreen");
  }
}

function reloadSim() {
  const godotFrame = document.getElementById("godotFrame");
  if (godotFrame) {
    const currentSrc = godotFrame.src;
    godotFrame.src = "";
    setTimeout(() => {
      godotFrame.src = currentSrc || "../web-simulation/ackermann4ws.html";
    }, 50);
  }
}

// --- ROTELLA MOUSE (SPEED SLIDER) ---
function handleScroll(sliderElement) {
  let currentVal = parseInt(sliderElement.value);
  let lastVal = parseInt(sliderElement.getAttribute("data-last") || 50);
  let delta = lastVal - currentVal;

  if (delta !== 0) {
    inviaRotella(delta * 30);
    sliderElement.setAttribute("data-last", currentVal);
  }
}

function inviaRotella(deltaY) {
  try {
    if (godotFrame.contentWindow && godotFrame.contentDocument) {
      const evt = new WheelEvent("wheel", {
        deltaY: deltaY,
        deltaX: 0,
        deltaZ: 0,
        deltaMode: 0,
        bubbles: true,
        cancelable: true,
      });
      const canvas = godotFrame.contentDocument.getElementById("canvas");
      if (canvas) canvas.dispatchEvent(evt);
      else godotFrame.contentDocument.dispatchEvent(evt);
    }
  } catch (e) {}
}

// --- EVENTI TASTIERA VERSO GODOT ---
const godotFrame = document.getElementById("godotFrame");

function inviaTasto(codice) {
  inviaEventoGodot("keydown", codice);
  setTimeout(() => inviaEventoGodot("keyup", codice), 100);
}

function inviaTastoGiù(codice) {
  inviaEventoGodot("keydown", codice);
}
function inviaTastoSu(codice) {
  inviaEventoGodot("keyup", codice);
}

function inviaEventoGodot(tipo, codice) {
  try {
    if (godotFrame.contentWindow && godotFrame.contentDocument) {
      const evt = new KeyboardEvent(tipo, {
        code: codice,
        key: codice.replace("Key", "").replace("Digit", ""),
        bubbles: true,
        cancelable: true,
      });
      const canvas = godotFrame.contentDocument.getElementById("canvas");
      if (canvas) canvas.dispatchEvent(evt);
      else godotFrame.contentDocument.dispatchEvent(evt);
    }
  } catch (e) {
    console.warn("Iframe non ancora pronto o cross-origin bloccato.");
  }
}

document.querySelectorAll(".overlay-btn").forEach((btn) => {
  btn.addEventListener("contextmenu", (e) => e.preventDefault());
});


