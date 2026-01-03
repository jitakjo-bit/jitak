
document.addEventListener("DOMContentLoaded", () => {
    const sidebar = document.getElementById("sidebar");
    const btnToggle = document.getElementById("btnToggleSidebar");
    const btnTheme = document.getElementById("btnTheme");

    if (btnToggle) {
        btnToggle.addEventListener("click", () => {
            sidebar.classList.toggle("collapsed");
        });
    }


    if (btnTheme) {
        btnTheme.addEventListener("click", () => {
            document.body.classList.toggle("theme-light");
            toast("Theme updated");
        });
    }


    const items = document.querySelectorAll(".reveal");
    if (!("IntersectionObserver" in window)) {
        items.forEach(el => el.classList.add("is-visible"));
    } else {
        const obs = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add("is-visible");
                    obs.unobserve(entry.target);
                }
            });
        }, { threshold: 0.12 });
        items.forEach(el => obs.observe(el));
    }


    const counters = document.querySelectorAll("[data-countup] .kpi-value");
    counters.forEach(el => {
        const target = parseInt(el.getAttribute("data-target") || "0", 10);
        animateCount(el, target, 700);
    });


    const canvas = document.getElementById("chartRegs");
    if (canvas && window.Chart && window.__chartLabels) {
        new Chart(canvas, {
            type: "line",
            data: {
                labels: window.__chartLabels || [],
                datasets: [
                    {
                        label: "Customers",
                        data: window.__chartCustomers || [],
                        tension: 0.35
                    },
                    {
                        label: "Providers",
                        data: window.__chartProviders || [],
                        tension: 0.35
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { labels: { color: "rgba(255,255,255,.75)" } } },
                scales: {
                    x: { ticks: { color: "rgba(255,255,255,.55)" }, grid: { color: "rgba(255,255,255,.06)" } },
                    y: { ticks: { color: "rgba(255,255,255,.55)" }, grid: { color: "rgba(255,255,255,.06)" } }
                }
            }
        });
    }
});

function animateCount(el, target, durationMs) {
    const start = 0;
    const startTime = performance.now();

    function step(now) {
        const t = Math.min(1, (now - startTime) / durationMs);
        const value = Math.floor(start + (target - start) * easeOutCubic(t));
        el.textContent = value.toString();
        if (t < 1) requestAnimationFrame(step);
    }
    requestAnimationFrame(step);
}

function easeOutCubic(t) {
    return 1 - Math.pow(1 - t, 3);
}

function toast(message) {
    const host = document.getElementById("toastHost");
    if (!host) return;

    const el = document.createElement("div");
    el.className = "toastx";
    el.innerHTML = `<div style="font-weight:700;margin-bottom:2px;">ServiceHub</div>
                  <div style="color:rgba(255,255,255,.75)">${escapeHtml(message)}</div>`;

    host.appendChild(el);
    setTimeout(() => { el.remove(); }, 2200);
}

function escapeHtml(s) {
    return (s || "").replace(/[&<>"']/g, c => ({
        "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
    }[c]));
}
