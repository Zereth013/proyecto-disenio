// 1. Cambio de tema claro/oscuro
(function initTheme() {
    const root = document.documentElement;
    const saved = localStorage.getItem('nexus-theme');
    const preferred = window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark';
    const theme = saved || preferred;
    root.setAttribute('data-bs-theme', theme);

    const btn = document.getElementById('theme-toggle');
    if (btn) {
        const apply = (t) => {
            btn.textContent = t === 'dark' ? 'Oscuro' : 'Claro';
            btn.setAttribute('aria-pressed', t === 'dark' ? 'true' : 'false');
            btn.setAttribute('aria-label', t === 'dark' ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro');
        };
        apply(theme);
        btn.addEventListener('click', () => {
            const next = root.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-bs-theme', next);
            localStorage.setItem('nexus-theme', next);
            apply(next);
        });
    }
})();

// 2. Filtro de búsqueda en biblioteca/descubrir (manipulación del DOM)
(function initSearch() {
    const input = document.getElementById('search-input');
    if (!input) return;
    const cards = document.querySelectorAll('.card');
    input.addEventListener('input', () => {
        const q = input.value.trim().toLowerCase();
        cards.forEach((card) => {
            const title = (card.querySelector('.card-title')?.textContent || '').toLowerCase();
            const col = card.closest('.col');
            if (col) col.classList.toggle('d-none', q !== '' && !title.includes(q));
        });
    });
})();

// 3. Validación de formularios de acceso (login / registro) + sonido de éxito
(function initAuthForms() {
    const forms = document.querySelectorAll('.auth-form');
    if (!forms.length) return;

    const successBox = document.getElementById('auth-success');
    const loginSound = new Audio('../media/audio/login.mp3');
    loginSound.preload = 'auto';

    const showSuccess = (message) => {
        if (!successBox) return;
        successBox.textContent = message;
        successBox.classList.remove('d-none');
        loginSound.currentTime = 0;
        loginSound.play().catch(() => {});
    };

    forms.forEach((form) => {
        const confirm = form.querySelector('#register-confirm');
        const password = form.querySelector('#register-password');
        const syncConfirmation = () => {
            if (!confirm || !password) return;
            confirm.setCustomValidity(confirm.value === password.value ? '' : 'Las contraseñas deben coincidir.');
        };

        if (confirm && password) {
            confirm.addEventListener('input', syncConfirmation);
            password.addEventListener('input', syncConfirmation);
        }

        form.addEventListener('submit', (e) => {
            e.preventDefault();
            e.stopPropagation();

            syncConfirmation();
            form.classList.add('was-validated');
            if (!form.checkValidity()) return;

            const isRegister = form.id === 'form-register';
            const email = form.querySelector('input[type="email"]')?.value || '';
            showSuccess(
                isRegister
                    ? `¡Cuenta creada para ${email}! Ya puedes acceder.`
                    : `¡Sesión iniciada como ${email}!`
            );
        });
    });
})();
