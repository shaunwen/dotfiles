(() => {
    // Served by `plantuml -picoweb`, which Neovim starts with the Vivify preview.
    const server = 'http://127.0.0.1:18080/svg/';

    const toHex = (text) =>
        Array.from(new TextEncoder().encode(text), (byte) => byte.toString(16).padStart(2, '0')).join('');

    // Vivify relabels unknown languages as plaintext, so diagrams are found by their @start line.
    const renderDiagrams = () => {
        document.querySelectorAll('#body-content .pre-wrapper').forEach((wrapper) => {
            const source = wrapper.querySelector('pre > code')?.textContent ?? '';
            if (wrapper.dataset.plantumlFailed || !/^\s*@start/.test(source)) return;

            const image = document.createElement('img');
            image.className = 'plantuml';
            image.alt = 'PlantUML diagram';
            image.src = server + '~h' + toHex(source.trim());
            image.onerror = () => {
                wrapper.dataset.plantumlFailed = 'true';
                console.warn(`PlantUML server not reachable at ${server}; start it with :lua require('config.plugins.plantuml-server').ensure_running()`);
                image.replaceWith(wrapper);
            };
            wrapper.replaceWith(image);
        });
    };

    renderDiagrams();
    new MutationObserver(renderDiagrams).observe(document.getElementById('body-content'), {
        childList: true,
    });
})();
