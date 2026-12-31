document.addEventListener('DOMContentLoaded', function () {
	const sheet = document.querySelector('.character-skills');
	if (sheet) {
		// BYOND replaces the document after each purchase.
		const key = 'trainingScroll';
		try {
			const top = sessionStorage.getItem(key);
			sessionStorage.removeItem(key);
			if (top) window.scrollTo(0, Number(top));
			sheet.addEventListener('click', function (event) {
				if (event.target.closest('.training-buttons a')) sessionStorage.setItem(key, window.scrollY);
			});
		} catch (error) { /* Storage may be disabled by the embedded browser. */ }
	}
	const countdown = document.getElementById('skill-countdown');
	if (countdown) {
		const deadline = Date.now() + Number(countdown.getAttribute('data-ticks')) * 100;
		function tick() {
			const left = Math.ceil((deadline - Date.now()) / 1000);
			if (left <= 0) {
				countdown.textContent = 'Expired';
				return;
			}
			countdown.textContent = Math.floor(left / 60) + ':' + ('0' + left % 60).slice(-2);
			if (left <= 60) countdown.style.color = '#ff9385';
			setTimeout(tick, 250);
		}
		tick();
	}
	const id = document.querySelector('meta[name="character-window"]').content;
	if (id === 'preferences_browser') {
		document.addEventListener('input', function (event) {
			const slider = event.target;
			if (slider.matches('.speech-pitch input')) slider.nextElementSibling.textContent = slider.value + '%';
		});
		document.addEventListener('change', function (event) {
			const slider = event.target;
			if (slider.matches('.speech-pitch input')) {
				window.location.href = 'byond://?src=' + slider.dataset.source + ';speech_pitch=' + slider.value;
			}
		});
	}
	const header = document.querySelector('.uiTitle');
	if (!header) return;
	function setWindow(property, value) {
		window.location.href = 'byond://winset?' + encodeURIComponent(id + '.' + property) + '=' + encodeURIComponent(value);
	}
	const form = document.querySelector('.character-choice');
	if (form) {
		const cancel = form.querySelector('.choice-cancel');
		const selected = () => form.querySelector('input:checked');
		const confirm = () => {
			window.location.href = 'byond://?src=' + form.dataset.source + ';choice=' + selected().value;
		};
		form.addEventListener('submit', function (event) {
			event.preventDefault();
			confirm();
		});
		form.addEventListener('dblclick', function (event) {
			if (event.target.closest('label')) confirm();
		});
		document.addEventListener('keydown', function (event) {
			if (event.key === 'Escape') {
				event.preventDefault();
				cancel.click();
			} else if (event.key === 'Enter' && event.target.matches('input')) {
				event.preventDefault();
				confirm();
			}
		});
		selected().focus();
		selected().scrollIntoView({ block: 'nearest' });
	}
	if (['Welcome', 'preferences_browser', 'latechoices', 'character_choice'].includes(id)) {
		const grip = document.createElement('div');
		grip.className = 'character-resize';
		grip.title = 'Drag to resize';
		document.body.appendChild(grip);
		const key = 'character-size-' + id;
		function resize(width, height) {
			const scale = window.devicePixelRatio || 1;
			const w = Math.min(screen.availWidth, Math.max(300, width));
			const h = Math.min(screen.availHeight, Math.max(200, height));
			setWindow('size', Math.round(w * scale) + 'x' + Math.round(h * scale));
		}
		let saved;
		try { saved = JSON.parse(localStorage.getItem(key)); } catch (_) {}
		if (saved && Number.isFinite(saved.width) && Number.isFinite(saved.height)) {
			resize(saved.width, saved.height);
		} else if (window.innerWidth > screen.availWidth || window.innerHeight > screen.availHeight) {
			resize(window.innerWidth, window.innerHeight);
		}
		let start, size, pending;
		grip.addEventListener('pointerdown', function (event) {
			if (event.button !== 0) return;
			event.preventDefault();
			start = { x: event.screenX, y: event.screenY, width: window.innerWidth, height: window.innerHeight };
			grip.setPointerCapture(event.pointerId);
		});
		grip.addEventListener('pointermove', function (event) {
			if (!start) return;
			size = { width: start.width + event.screenX - start.x, height: start.height + event.screenY - start.y };
			if (!pending) pending = requestAnimationFrame(function () {
				pending = null;
				resize(size.width, size.height);
			});
		});
		grip.addEventListener('lostpointercapture', function () {
			start = null;
			if (size) {
				try { localStorage.setItem(key, JSON.stringify(size)); } catch (_) {}
			}
		});
	}
	header.classList.add('character-window-title');
	if (document.querySelector('meta[name="character-window-close"]').content === '1') {
		const close = document.createElement('button');
		close.type = 'button';
		close.className = 'character-window-close';
		close.setAttribute('aria-label', 'Close window');
		close.textContent = '×';
		close.addEventListener('click', function () {
			if (form) form.querySelector('.choice-cancel').click();
			else setWindow('is-visible', 'false');
		});
		header.appendChild(close);
	}
	let drag = null;
	let pendingPosition = null;
	let frame = null;
	function flushPosition() {
		frame = null;
		if (pendingPosition === null) return;
		setWindow('pos', pendingPosition);
		pendingPosition = null;
	}
	header.addEventListener('pointerdown', function (event) {
		if (event.button !== 0 || event.target.closest('button')) return;
		drag = {
			x: event.screenX - window.screenLeft,
			y: event.screenY - window.screenTop
		};
		header.setPointerCapture(event.pointerId);
		event.preventDefault();
	});
	header.addEventListener('pointermove', function (event) {
		if (!drag) return;
		const ratio = window.devicePixelRatio || 1;
		pendingPosition = Math.round((event.screenX - drag.x) * ratio) + ',' + Math.round((event.screenY - drag.y) * ratio);
		if (frame === null) frame = requestAnimationFrame(flushPosition);
	});
	header.addEventListener('lostpointercapture', function () { drag = null; });
	header.addEventListener('pointerup', function () { drag = null; });
});
