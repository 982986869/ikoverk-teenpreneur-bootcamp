const menuToggle = document.querySelector('.menu-toggle');
const mainNav = document.querySelector('.main-nav');

if (menuToggle && mainNav) {
  const closeMenu = () => {
    mainNav.classList.remove('open');
    menuToggle.setAttribute('aria-expanded', 'false');
  };

  menuToggle.addEventListener('click', () => {
    const isOpen = mainNav.classList.toggle('open');
    menuToggle.setAttribute('aria-expanded', String(isOpen));
  });

  mainNav.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => {
      closeMenu();
    });
  });

  document.addEventListener('click', (event) => {
    if (!mainNav.contains(event.target) && !menuToggle.contains(event.target)) {
      closeMenu();
    }
  });

  window.addEventListener('resize', () => {
    if (window.innerWidth > 860) {
      closeMenu();
    }
  });
}

const countdownEl = document.querySelector('.countdown');
if (countdownEl) {
  const targetDate = new Date(countdownEl.dataset.cohortDate).getTime();

  const dayNode = document.getElementById('days');
  const hourNode = document.getElementById('hours');
  const minuteNode = document.getElementById('minutes');

  const pad = (value) => String(Math.max(0, value)).padStart(2, '0');

  const updateClock = () => {
    const now = Date.now();
    const remaining = targetDate - now;

    if (remaining <= 0) {
      dayNode.textContent = '00';
      hourNode.textContent = '00';
      minuteNode.textContent = '00';
      return;
    }

    const days = Math.floor(remaining / (1000 * 60 * 60 * 24));
    const hours = Math.floor((remaining / (1000 * 60 * 60)) % 24);
    const minutes = Math.floor((remaining / (1000 * 60)) % 60);

    dayNode.textContent = pad(days);
    hourNode.textContent = pad(hours);
    minuteNode.textContent = pad(minutes);
  };

  updateClock();
  setInterval(updateClock, 60000);
}

const faqTriggers = document.querySelectorAll('.faq-trigger');
faqTriggers.forEach((trigger) => {
  trigger.addEventListener('click', () => {
    const item = trigger.closest('.faq-item');
    const content = item.querySelector('.faq-content');
    const isOpen = trigger.getAttribute('aria-expanded') === 'true';

    trigger.setAttribute('aria-expanded', String(!isOpen));
    content.style.maxHeight = isOpen ? '0px' : `${content.scrollHeight}px`;
  });
});

const applyForm = document.querySelector('.apply-form');
if (applyForm) {
  const submitBtn = applyForm.querySelector('button[type="button"]');
  const requiredInputs = applyForm.querySelectorAll('input[required]');
  const statusBox = applyForm.querySelector('.form-status');

  const setStatus = (type, message) => {
    if (!statusBox) return;
    statusBox.className = `form-status ${type} visible`;
    statusBox.textContent = message;
  };

  requiredInputs.forEach((input) => {
    input.addEventListener('input', () => {
      input.classList.remove('invalid');
    });
  });

  if (submitBtn) {
    submitBtn.addEventListener('click', () => {
      let hasError = false;

      requiredInputs.forEach((input) => {
        const value = input.value.trim();
        if (!value) {
          input.classList.add('invalid');
          hasError = true;
        } else {
          input.classList.remove('invalid');
        }
      });

      if (hasError) {
        setStatus('error', 'Please complete mother name, phone, and student details so we can call you.');
        return;
      }

      setStatus('success', 'Thank you. Our coordinator will call you shortly to confirm details.');
    });
  }
}

const revealItems = document.querySelectorAll('.reveal');
const observer = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add('active');
        observer.unobserve(entry.target);
      }
    });
  },
  { threshold: 0.08 }
);

revealItems.forEach((item) => observer.observe(item));
