const CACHE_NAME = 'ackermann-4ws-v1';

// Risorse base dell'interfaccia (App Shell) da mettere subito in memoria
const urlsToCache = [
    './',
    './index.html',
    './assets/images/A4WS.png',
    './assets/images/512.png',
    './assets/images/Withe.svg',
    'https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css',
    'https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;800&family=JetBrains+Mono:wght@400;700&display=swap',
    'https://storage.ko-fi.com/cdn/scripts/overlay-widget.js'
];

// 1. Installazione del Service Worker (Resiliente)
self.addEventListener('install', event => {
    self.skipWaiting(); // Forza l'aggiornamento immediato se c'è una nuova versione
    event.waitUntil(
        caches.open(CACHE_NAME).then(async (cache) => {
            console.log('Cache aperta. Inizio salvataggio risorse...');
            
            // Scarica i file UNO AD UNO per evitare che un 404 blocchi l'intera installazione
            for (let url of urlsToCache) {
                try {
                    await cache.add(url);
                    console.log(`[Cache OK] ${url}`);
                } catch (error) {
                    // Se un file fallisce (es. Withe.svg non c'è, o FontAwesome blocca per CORS), 
                    // viene segnalato ma NON blocca il resto dell'app!
                    console.warn(`[Cache FALLITA - Ignorato] ${url}`, error);
                }
            }
        })
    );
});

// 2. Attivazione e pulizia delle vecchie versioni (per non intasare la memoria)
self.addEventListener('activate', event => {
    event.waitUntil(
        caches.keys().then(cacheNames => {
            return Promise.all(
                cacheNames.map(cacheName => {
                    if (cacheName !== CACHE_NAME) {
                        console.log('Pulizia vecchia cache:', cacheName);
                        return caches.delete(cacheName);
                    }
                })
            );
        })
    );
    self.clients.claim();
});

// 3. Intercettazione delle richieste (Network First, fallback to Cache)
self.addEventListener('fetch', event => {
    // In cima all'event 'fetch' del tuo sw.js personale:
    if (event.request.url.includes('ackermann4ws.service.worker.js')) return;
    // Ignora le richieste che non sono "GET"
    if (event.request.method !== 'GET') return;

    const url = new URL(event.request.url);

    // ⭐ REGOLA PER I DOMINI ESTERNI (Ko-fi, FontAwesome, ecc.)
    if (url.origin !== self.location.origin) {
        event.respondWith(
            fetch(event.request).catch(err => {
                console.warn(`[Network] Impossibile caricare la risorsa esterna: ${url.href}`, err);
                
                // CRITICO: Se la risorsa esterna fallisce e non è in cache, 
                // dobbiamo simulare una risposta di errore di rete pulita invece di ritornare undefined
                return new Response('Network error for external resource', {
                    status: 408,
                    statusText: 'Network Error'
                });
            })
        );
        return;
    }

    // REGOLA PER I FILE LOCALI DEL TUO SITO
    event.respondWith(
        fetch(event.request)
            .then(response => {
                if (response && response.status === 200 && response.type === 'basic') {
                    const responseToCache = response.clone();
                    caches.open(CACHE_NAME).then(cache => {
                        cache.put(event.request, responseToCache);
                    });
                }
                return response;
            })
            .catch(() => {
                return caches.match(event.request);
            })
    );
});
