/* =========================================================
   maite.sys · interacciones (JavaScript sin librerías)
   ========================================================= */
document.documentElement.classList.add('js');

const menosMovimiento = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const tactil = window.matchMedia('(hover: none)').matches;
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];

/* ---------- 1. Red de nodos del fondo (canvas) ----------
   Nodos que flotan, se conectan si están cerca y, de vez en cuando,
   un "paquete" rosa viaja de un nodo a otro, como en una red real. */
(function redDeNodos() {
    const canvas = $('#red');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const colores = ['#B9A3E3', '#E7A3C3', '#7A4FC0', '#C9B6EC'];
    let ancho, alto, nodos = [], paquetes = [], raton = { x: -999, y: -999 }, animando = true, dpr;

    function crear() {
        dpr = Math.min(window.devicePixelRatio || 1, 2);
        ancho = canvas.offsetWidth; alto = canvas.offsetHeight;
        canvas.width = ancho * dpr; canvas.height = alto * dpr;
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        const total = Math.round(Math.min(70, Math.max(22, ancho * alto / 22000)));
        nodos = Array.from({ length: total }, () => ({
            x: Math.random() * ancho, y: Math.random() * alto,
            vx: (Math.random() - .5) * .28, vy: (Math.random() - .5) * .28,
            r: 1.6 + Math.random() * 2.4, c: colores[Math.floor(Math.random() * colores.length)]
        }));
        paquetes = [];
    }

    const DIST = 150;
    function dibujar() {
        ctx.clearRect(0, 0, ancho, alto);
        for (const n of nodos) {
            n.x += n.vx; n.y += n.vy;
            if (n.x < 0 || n.x > ancho) n.vx *= -1;
            if (n.y < 0 || n.y > alto) n.vy *= -1;
            const dx = n.x - raton.x, dy = n.y - raton.y, d = Math.hypot(dx, dy);
            if (d < 120) { n.x += dx / d * .8; n.y += dy / d * .8; }
        }
        for (let i = 0; i < nodos.length; i++) {
            for (let j = i + 1; j < nodos.length; j++) {
                const a = nodos[i], b = nodos[j], d = Math.hypot(a.x - b.x, a.y - b.y);
                if (d < DIST) {
                    ctx.strokeStyle = `rgba(122, 79, 192, ${(1 - d / DIST) * .22})`;
                    ctx.lineWidth = 1;
                    ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke();
                    if (animando && Math.random() < .0009 && paquetes.length < 8) paquetes.push({ a, b, t: 0 });
                }
            }
        }
        for (const n of nodos) {
            ctx.fillStyle = n.c; ctx.globalAlpha = .8;
            ctx.beginPath(); ctx.arc(n.x, n.y, n.r, 0, Math.PI * 2); ctx.fill();
        }
        ctx.globalAlpha = 1;
        paquetes = paquetes.filter(p => (p.t += .012) < 1);
        for (const p of paquetes) {
            const x = p.a.x + (p.b.x - p.a.x) * p.t, y = p.a.y + (p.b.y - p.a.y) * p.t;
            const g = ctx.createRadialGradient(x, y, 0, x, y, 9);
            g.addColorStop(0, 'rgba(181, 72, 122, .95)'); g.addColorStop(1, 'rgba(231, 163, 195, 0)');
            ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, 9, 0, Math.PI * 2); ctx.fill();
        }
    }

    function bucle() { if (animando) { dibujar(); requestAnimationFrame(bucle); } }

    crear(); dibujar();
    if (menosMovimiento) return;
    requestAnimationFrame(bucle);

    let t; window.addEventListener('resize', () => { clearTimeout(t); t = setTimeout(() => { crear(); dibujar(); }, 200); });
    canvas.parentElement.addEventListener('pointermove', e => {
        const r = canvas.getBoundingClientRect(); raton = { x: e.clientX - r.left, y: e.clientY - r.top };
    });
    canvas.parentElement.addEventListener('pointerleave', () => raton = { x: -999, y: -999 });
    // Pausa la animación cuando el inicio no se ve (ahorra batería)
    new IntersectionObserver(([e]) => {
        const antes = animando; animando = e.isIntersecting;
        if (animando && !antes) requestAnimationFrame(bucle);
    }).observe(canvas);
})();

/* ---------- 2. Texto que se escribe solo ---------- */
(function escribir() {
    const el = $('#escribiendo');
    if (!el || menosMovimiento) return;
    const frases = JSON.parse(el.dataset.frases);
    let f = 0, i = 0, borrando = false;
    el.textContent = '';
    (function paso() {
        const frase = frases[f];
        el.textContent = frase.slice(0, i);
        if (!borrando && i < frase.length) { i++; return setTimeout(paso, 55); }
        if (!borrando) { borrando = true; return setTimeout(paso, 2200); }
        if (i > 0) { i--; return setTimeout(paso, 25); }
        borrando = false; f = (f + 1) % frases.length; setTimeout(paso, 350);
    })();
})();

/* ---------- 3. Cabecera, menú móvil y sección activa ---------- */
(function navegacion() {
    const cab = $('#cabecera'), boton = $('#menu-boton'), menu = $('#menu');
    const alHacerScroll = () => cab.classList.toggle('con-fondo', scrollY > 30);
    alHacerScroll(); addEventListener('scroll', alHacerScroll, { passive: true });

    const cerrar = () => { menu.classList.remove('abierto'); boton.setAttribute('aria-expanded', 'false'); document.body.style.overflow = ''; };
    boton.addEventListener('click', () => {
        const abierto = menu.classList.toggle('abierto');
        boton.setAttribute('aria-expanded', abierto);
        document.body.style.overflow = abierto ? 'hidden' : '';
    });
    $$('a', menu).forEach(a => a.addEventListener('click', cerrar));
    addEventListener('keydown', e => e.key === 'Escape' && cerrar());

    const enlaces = $$('.menu a[href^="#"]');
    const obs = new IntersectionObserver(entradas => entradas.forEach(e => {
        if (e.isIntersecting) enlaces.forEach(a => a.classList.toggle('activo', a.getAttribute('href') === '#' + e.target.id));
    }), { rootMargin: '-45% 0px -50% 0px' });
    $$('main section[id]').forEach(sec => obs.observe(sec));
})();

/* ---------- 4. Aparición al hacer scroll + contador ---------- */
(function revelar() {
    const els = $$('.revelar');
    // pequeño retraso escalonado entre hermanos
    els.forEach(el => {
        const hermanos = $$(':scope > .revelar', el.parentElement);
        el.style.setProperty('--retraso', `${Math.min(hermanos.indexOf(el), 5) * 0.08}s`);
    });
    const obs = new IntersectionObserver(entradas => entradas.forEach(e => {
        if (!e.isIntersecting) return;
        e.target.classList.add('visible'); obs.unobserve(e.target);
        const num = $('[data-contar]', e.target);
        if (num && !menosMovimiento) contar(num);
    }), { threshold: .12 });
    els.forEach(el => obs.observe(el));

    function contar(el) {
        const fin = +el.dataset.contar, ini = performance.now(), dur = 1400;
        (function paso(t) {
            const p = Math.min((t - ini) / dur, 1), suave = 1 - Math.pow(1 - p, 3);
            el.textContent = Math.round(fin * suave);
            if (p < 1) requestAnimationFrame(paso);
        })(ini);
    }
})();

/* ---------- 5. Línea de tiempo que se ilumina ---------- */
(function lineaDeTiempo() {
    const linea = $('#linea');
    if (!linea || menosMovimiento) return;
    const actualizar = () => {
        const r = linea.getBoundingClientRect(), vh = innerHeight;
        const p = Math.min(Math.max((vh * .75 - r.top) / r.height, 0), 1);
        linea.style.setProperty('--progreso', p.toFixed(3));
    };
    actualizar(); addEventListener('scroll', actualizar, { passive: true });
})();

/* ---------- 6. Filtros de proyectos ---------- */
(function filtros() {
    const botones = $$('.filtro'), proyectos = $$('.proyecto');
    botones.forEach(b => b.addEventListener('click', () => {
        botones.forEach(x => { x.classList.toggle('activo', x === b); x.setAttribute('aria-pressed', x === b); });
        const f = b.dataset.filtro;
        proyectos.forEach(p => {
            const ver = f === 'todos' || p.dataset.cat.split(' ').includes(f);
            p.classList.toggle('oculto', !ver);
            if (ver) p.classList.add('visible');
        });
    }));
})();

/* ---------- 7. Tarjetas con inclinación 3D y brillo ---------- */
(function inclinar() {
    if (menosMovimiento || tactil) return;
    $$('.proyecto__enlace').forEach(card => {
        card.addEventListener('pointermove', e => {
            const r = card.getBoundingClientRect();
            const x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
            card.style.setProperty('--ry', `${(x - .5) * 7}deg`);
            card.style.setProperty('--rx', `${(.5 - y) * 7}deg`);
            card.style.setProperty('--mx', `${x * 100}%`);
            card.style.setProperty('--my', `${y * 100}%`);
        });
        card.addEventListener('pointerleave', () => { card.style.setProperty('--rx', '0deg'); card.style.setProperty('--ry', '0deg'); });
    });
})();

/* ---------- 8. Terminal interactiva ---------- */
(function terminal() {
    const cuerpo = $('#terminal-cuerpo'), form = $('#terminal-form'), input = $('#terminal-input');
    if (!form) return;
    const historial = []; let pos = 0;

    const comandos = {
        help: () => [
            'Comandos disponibles:',
            '  <span class="blanco">whoami</span>               quién soy',
            '  <span class="blanco">cat sobre-mi.txt</span>     un poco más de mí',
            '  <span class="blanco">ls proyectos</span>         mis prácticas documentadas',
            '  <span class="blanco">cat skills.conf</span>      con qué trabajo',
            '  <span class="blanco">cat disponibilidad.txt</span>  cuándo puedo empezar',
            '  <span class="blanco">contacto</span>             cómo hablar conmigo',
            '  <span class="blanco">ping maite</span>           ¿sigo ahí?',
            '  <span class="blanco">clear</span>                limpiar la pantalla'
        ],
        whoami: () => ['maite willinski · técnica SMR · estudiante de 1.º de ASIR (FP Dual)'],
        'cat sobre-mi.txt': () => [
            'Vengo de SMR, con 400 h de prácticas en soporte informático.',
            'Ahora en ASIR: Linux, Windows Server, AWS, Wireshark y switches Cisco.',
            'Me gusta entender por qué algo falla y dejarlo documentado ♡'
        ],
        'ls proyectos': () => [
            '<span class="rosa">conmutacion-stp/</span>       switches Cisco y Spanning Tree',
            '<span class="rosa">redes-wireshark/</span>       subnetting y capturas ARP, DNS, HTTP',
            '<span class="rosa">arranque-dual-grub/</span>    Windows + Ubuntu y recuperación de GRUB',
            '<span class="rosa">redes-windows-ubuntu/</span>  IP estática, firewall y archivo hosts',
            '<span class="rosa">servidores-web-aws/</span>    EC2, nginx, IIS y VPC con bastión',
            '<span class="rosa">diagnostico-hardware/</span>  UEFI, S.M.A.R.T. y test de RAM',
            '→ más abajo, en la sección Proyectos'
        ],
        'cat skills.conf': () => [
            '[sistemas]  windows, linux, windows-server, active-directory, virtualbox',
            '[redes]     tcp/ip, vlsm, dhcp, dns, vlan, stp, cisco-ios, wireshark',
            '[cloud]     aws-ec2, vpc, ssh, rdp, nginx, iis',
            '[soporte]   diagnóstico, formateo, clonación, atención al cliente'
        ],
        'cat disponibilidad.txt': () => [
            'estado:   <span class="blanco">● disponible</span>',
            'busco:    prácticas duales (~300 h)',
            'desde:    febrero/marzo de 2027',
            'áreas:    sistemas · redes · soporte técnico'
        ],
        contacto: () => [
            'email:     maitewillinskigonzalez@gmail.com',
            'linkedin:  /in/maite-willinski-gonzález',
            'github:    github.com/Maite-Willinski'
        ],
        'ping maite': () => [
            'PING maite (Écija, Sevilla): 56 bytes de ganas de aprender',
            '64 bytes from maite: icmp_seq=1 ttl=64 time=0.4 ms',
            '64 bytes from maite: icmp_seq=2 ttl=64 time=0.3 ms',
            '--- maite ping statistics ---',
            '2 paquetes enviados, 2 recibidos, <span class="rosa">0% de pérdida ♡</span>'
        ],
        sudo: () => ['[sudo] permiso concedido ♡ para contratarme: escríbeme a maitewillinskigonzalez@gmail.com'],
    };
    const alias = { ls: 'ls proyectos', skills: 'cat skills.conf', 'sobre-mi': 'cat sobre-mi.txt', disponibilidad: 'cat disponibilidad.txt', ping: 'ping maite', ayuda: 'help' };

    function escribirLinea(html, clase) {
        const p = document.createElement('p'); p.innerHTML = html; if (clase) p.className = clase; cuerpo.appendChild(p);
    }
    function ejecutar(cmd) {
        cmd = cmd.trim(); if (!cmd) return;
        historial.push(cmd); pos = historial.length;
        escribirLinea(`<span class="prompt">maite@portfolio:~$</span> ${cmd.replace(/[<>&]/g, c => ({ '<': '&lt;', '>': '&gt;', '&': '&amp;' }[c]))}`);
        const clave = cmd.toLowerCase();
        if (clave === 'clear') { cuerpo.innerHTML = ''; return; }
        const fn = comandos[clave] || comandos[alias[clave]] || (clave.startsWith('sudo') && comandos.sudo);
        (fn ? fn() : [`comando no encontrado: ${clave.split(' ')[0].replace(/[<>&]/g, '')} · prueba con <span class="blanco">help</span>`])
            .forEach(l => escribirLinea(l));
        cuerpo.scrollTop = cuerpo.scrollHeight;
    }

    form.addEventListener('submit', e => { e.preventDefault(); ejecutar(input.value); input.value = ''; });
    input.addEventListener('keydown', e => {
        if (e.key === 'ArrowUp' && pos > 0) { input.value = historial[--pos]; e.preventDefault(); }
        if (e.key === 'ArrowDown') { pos = Math.min(pos + 1, historial.length); input.value = historial[pos] || ''; }
    });
    $$('.terminal__atajos button').forEach(b => b.addEventListener('click', () => ejecutar(b.dataset.cmd)));
    $('#terminal').addEventListener('click', e => { if (!e.target.closest('button') && !tactil) input.focus({ preventScroll: true }); });
})();

/* ---------- 9. Copiar email ---------- */
(function copiar() {
    const b = $('#copiar'), estado = $('#copiar-estado');
    if (!b) return;
    b.addEventListener('click', async () => {
        try { await navigator.clipboard.writeText(b.dataset.texto); estado.textContent = '· ¡copiado! ♡'; }
        catch { estado.textContent = '· selecciónalo para copiar'; }
        setTimeout(() => estado.textContent = '· copiar', 2200);
    });
})();

/* ---------- 10. Oculta "Descargar CV" si el PDF aún no está subido ---------- */
(function comprobarCV() {
    const b = $('#boton-cv');
    if (!b || location.protocol === 'file:') return;
    fetch(b.getAttribute('href'), { method: 'HEAD' }).then(r => { if (!r.ok) b.hidden = true; }).catch(() => {});
})();
