const parameterDefinitions = [
  {
    key: 'beta',
    label: 'Disconteringsfactor',
    symbol: 'β',
    min: 0.90,
    max: 0.99,
    step: 0.001,
    value: 0.95,
    description: 'Geeft aan hoe sterk toekomstige consumptie weegt ten opzichte van huidige consumptie. Een hogere waarde maakt sparen en investeren aantrekkelijker.'
  },
  {
    key: 'capital_share',
    label: 'Kapitaalaandeel',
    symbol: 'α',
    min: 0.20,
    max: 0.50,
    step: 0.01,
    value: 0.33,
    description: 'Aandeel van kapitaal in de productie van het finale goed. De overige productiefactoren zijn arbeid en energie.'
  },
  {
    key: 'delta_k',
    label: 'Kapitaaldepreciatie',
    symbol: 'δₖ',
    min: 0.02,
    max: 0.15,
    step: 0.005,
    value: 0.08,
    description: 'Fraction van de kapitaalvoorraad dat per periode afneemt door slijtage en veroudering.'
  },
  {
    key: 'kappa',
    label: 'Emissiecoëfficient',
    symbol: 'κ',
    min: 10,
    max: 300,
    step: 5,
    value: 150,
    description: 'Hoeveel CO₂ (GtC) per eenheid dirty energy wordt uitgestoten. Hogere waarden maken het klimaatpad gevoeliger voor energieproductie.'
  },
  {
    key: 'nu_d',
    label: 'Klimaatschadeparameter',
    symbol: 'ν_d',
    min: 0.001,
    max: 0.20,
    step: 0.005,
    value: 0.05,
    description: 'Sterkte van de klimaatschade volgens de Krusell-Smith functie: Z = 0,02 + 0,98·exp(−ν_d·(T−T*)²). Hogere waarden betekenen meer TFP-verlies bij opwarming.'
  },
  {
    key: 'phi_0',
    label: 'Basisaandeel dirty energy',
    symbol: 'φ₀',
    min: 0.10,
    max: 0.90,
    step: 0.05,
    value: 0.5,
    description: 'Aandeel dirty energy bij een koolstofbelasting van nul, vóór de aanpassing door de elasticiteit.'
  },
  {
    key: 'elasticity_e',
    label: 'Clean/dirty elasticiteit',
    symbol: 'ε',
    min: 0.5,
    max: 5.0,
    step: 0.1,
    value: 2.0,
    description: 'Geeft aan hoe sterk het dirty energy-aandeel daalt wanneer de koolstofbelasting stijgt.'
  },
  {
    key: 'h_e',
    label: 'Land naar energy sector',
    symbol: 'h_e',
    min: 0.05,
    max: 0.60,
    step: 0.01,
    value: 0.2,
    description: 'Aandeel van de vaste landvoorraad dat naar energy productie gaat. De rest blijft beschikbaar voor vegetatie en koolstofopslag; meer energy-land betekent ook meer landgebruikswijziging (LUC).'
  },
  {
    key: 'g_v',
    label: 'Investering in vegetatie',
    symbol: 'g_v',
    min: 0.0,
    max: 0.10,
    step: 0.005,
    value: 0.01,
    description: 'Aandeel van de output dat de overheid investeert in vegetatie (het "regrowth"-instrument). Deze investering bouwt de vegetatie-koolstofvoorraad C_v op, die het nut verhoogt en koolstof vastlegt.'
  },
  {
    key: 'tau_w',
    label: 'Loonbelasting',
    symbol: 'τ_w',
    min: 0.0,
    max: 0.50,
    step: 0.01,
    value: 0.20,
    description: 'Belasting op arbeidsinkomen. Verlaagt het nettoloon en drukt het arbeidenaanbod.'
  },
  {
    key: 'tau_k',
    label: 'Kapitaalbelasting',
    symbol: 'τ_k',
    min: 0.0,
    max: 0.50,
    step: 0.01,
    value: 0.10,
    description: 'Belasting op het kapitaalinkomen. Verlaagt het nettorendement op sparen en investeringen.'
  },
  {
    key: 'tau_c',
    label: 'Consumptiebelasting',
    symbol: 'τ_c',
    min: 0.0,
    max: 0.30,
    step: 0.01,
    value: 0.05,
    description: 'Belasting op consumptie. Maakt consumptie duurder ten opzichte van sparen en vrije tijd.'
  },
  {
    key: 'rho_a',
    label: 'Pensioenvervangingspercentage',
    symbol: 'ρ_a',
    min: 0.0,
    max: 1.0,
    step: 0.05,
    value: 0.5,
    description: 'Netto pensioenvervangingspercentage van het PAYG-systeem. Het pensioen van gepensioneerden (j=10..12) is rho_a keer het gemiddelde netto arbeidsinkomen van werkenden.'
  },
  {
    key: 'nu_b',
    label: 'Erfenisgewicht',
    symbol: 'ν_b',
    min: 0.0,
    max: 10.0,
    step: 0.1,
    value: 3.70,
    description: 'Sterkte van het erfenismotief: huishoudens laten een erfenis b na (b = ν_b·(1+τ_c)·c₁₂) die de volgende generatie erft. Hogere waarden leiden tot meer kapitaalaccumulatie en een lagere rente. ν_b = 3.70 is gekalibreerd op een netto MPK van 5%; ν_b = 0 reproduceert het basismodel zonder erfenismotief.'
  },
  {
    key: 'tax_shock',
    label: 'Koolstofbelasting',
    symbol: 'tax',
    min: 0.0,
    max: 0.20,
    step: 0.005,
    value: 0.05,
    description: 'Permanente koolstofbelasting per eenheid dirty energy in de simulatie. Verlaagt dirty energy, emissies en daarmee de temperatuur en klimaatschade.'
  }
];

const scenarioPresets = {
  growth: { label: 'Growth (basis)', values: { tax_shock: 0.02, g_v: 0.01 } },
  degrowth: { label: 'Degrowth', values: { tax_shock: 0.15, g_v: 0.01 } },
  regrowth: { label: 'Regrowth', values: { tax_shock: 0.05, g_v: 0.05 } }
};

const variableDefinitions = {
  Y: {
    label: 'BBP / productie',
    description: 'Totale productie in het model, bepaald door technologie, kapitaal, arbeid en energie. Klimaatschade verlaagt via TFP (A) de productiviteit.'
  },
  C: {
    label: 'Aggregate consumptie',
    description: 'Totale consumptie van alle 12 generaties samen (C = som van c1..c12).'
  },
  K: {
    label: 'Kapitaalvoorraad',
    description: 'Aggregaat kapitaal, gelijk aan het totale vermogen (sparen) van alle leefende generaties inclusief de geërfde erfenis: K = som van om1..om11 + b.'
  },
  c1: {
    label: 'Consumptie generatie 1 (jong)',
    description: 'Consumptie van de jongste werkende generatie. In het OLG-model verschilt de consumptie per levensfase.'
  },
  c12: {
    label: 'Consumptie generatie 12 (oud)',
    description: 'Consumptie van de oudste, gepensioneerde generatie. Vergelijken met c1 toont de consumptie over de levensloop.'
  },
  E_d: {
    label: 'Dirty energy',
    description: 'De vervuilende energiebron. De koolstofbelasting verlaagt dit aandeel via de clean/dirty elasticiteit.'
  },
  CO2_a: {
    label: 'CO₂ in de atmosfeer',
    description: 'CO₂-concentratie in de atmosfeer als afwijking van het pre-industriële niveau (GtC). Emissies uit dirty energy verhogen deze stock; vegetatie en ocean nemen koolstof op.'
  },
  T_a: {
    label: 'Temperatuuranomalie',
    description: 'Atmosferische temperatuuranomalie (°C ten opzichte van 1900). Reageert op CO₂ in de atmosfeer en op warmte-uitwisseling met de diepzee.'
  },
  D: {
    label: 'Klimaatschade',
    description: 'Fraction van de TFP die verloren gaat door opwarming, volgens de Krusell-Smith damage functie D = 1 − Z(T)/Z(1900).'
  },
  C_v: {
    label: 'Vegetatie-koolstof',
    description: 'Koolstofvoorraad in vegetatie (GtC). Groeit door CO₂-opname en overheidsinvesteringen (regrowth), en wordt afgebroken naar detritus en bodem.'
  },
  pp: {
    label: 'PAYG-pensioen',
    description: 'Pensioen per gepensioneerde generatie (j=10..12), gefinancierd door de werkende generaties (PAYG).'
  },
  b: {
    label: 'Erfenis',
    description: 'Erfenis die elk huishouden nalaat aan de volgende generatie (b = ν_b·(1+τ_c)·c₁₂). De volgende generatie erft dit als startvermogen.'
  },
  R: {
    label: 'Rentevoet',
    description: 'Bruto marginale product van kapitaal (R = α·Y/K). Netto MPK = R − δₖ. Bij ν_b = 3.70 is de netto MPK gekalibreerd op 5%.'
  }
};

const chartVariables = ['Y', 'C', 'K', 'E_d', 'CO2_a', 'T_a', 'D', 'C_v', 'c1', 'c12', 'pp', 'b', 'R'];
const controlsElement = document.getElementById('controls');
const statusElement = document.getElementById('status');
const chartsElement = document.getElementById('charts');
const simulationCache = new Map();
const pendingSimulations = new Map();
let simulationTimer;
let simulationVersion = 0;

function createInfoBox(title, description, accessibleLabel) {
  const details = document.createElement('details');
  details.className = 'info-box';
  const summary = document.createElement('summary');
  summary.textContent = 'i';
  summary.title = 'Toon uitleg';
  summary.setAttribute('aria-label', accessibleLabel);
  const content = document.createElement('div');
  content.className = 'info-content';
  const heading = document.createElement('strong');
  heading.textContent = title;
  const paragraph = document.createElement('p');
  paragraph.textContent = description;
  content.append(heading, paragraph);
  details.append(summary, content);
  return details;
}

function buildControls() {
  controlsElement.replaceChildren();
  for (const definition of parameterDefinitions) {
    const control = document.createElement('div');
    control.className = 'control';
    const heading = document.createElement('div');
    heading.className = 'control-heading';
    const label = document.createElement('label');
    label.htmlFor = `parameter-${definition.key}`;
    const title = document.createElement('span');
    title.textContent = definition.label;
    const symbol = document.createElement('span');
    symbol.className = 'parameter-symbol';
    symbol.textContent = `(${definition.symbol})`;
    label.append(title, symbol);
    const output = document.createElement('output');
    output.setAttribute('for', label.htmlFor);
    output.textContent = definition.value;
    const info = createInfoBox(
      `${definition.symbol} · ${definition.label}`,
      definition.description,
      `Uitleg over ${definition.label}`
    );
    const input = document.createElement('input');
    input.type = 'range';
    input.id = label.htmlFor;
    input.min = definition.min;
    input.max = definition.max;
    input.step = definition.step;
    input.value = definition.value;
    input.dataset.parameter = definition.key;
    input.addEventListener('input', () => {
      output.textContent = input.value;
      scheduleSimulation();
    });
    heading.append(label, output, info);
    control.append(heading, input);
    controlsElement.appendChild(control);
  }
}

function buildScenarioButtons() {
  const container = document.getElementById('scenarios');
  for (const [key, preset] of Object.entries(scenarioPresets)) {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'scenario-button';
    button.dataset.scenario = key;
    button.textContent = preset.label;
    button.addEventListener('click', () => applyScenario(key));
    container.appendChild(button);
  }
}

function setParameterValue(key, value) {
  const input = controlsElement.querySelector(`input[data-parameter="${key}"]`);
  if (!input) {
    return;
  }
  input.value = value;
  input.closest('.control').querySelector('output').textContent = value;
}

function applyScenario(key) {
  const preset = scenarioPresets[key];
  for (const definition of parameterDefinitions) {
    setParameterValue(definition.key, definition.value);
  }
  for (const [param, value] of Object.entries(preset.values)) {
    setParameterValue(param, value);
  }
  scheduleSimulation();
}

function currentParameters() {
  const parameters = {};
  for (const input of controlsElement.querySelectorAll('input[data-parameter]')) {
    parameters[input.dataset.parameter] = Number(input.value);
  }
  return parameters;
}

function simulationKey(parameters) {
  return JSON.stringify(Object.keys(parameters).sort().map(key => [key, parameters[key]]));
}

function requestSimulation(parameters, key) {
  if (pendingSimulations.has(key)) {
    return pendingSimulations.get(key);
  }
  const request = (async () => {
    const response = await fetch('/api/simulate', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(parameters)
    });
    const result = await response.json();
    if (!response.ok) {
      throw new Error(result.error || `HTTP ${response.status}`);
    }
    simulationCache.set(key, result);
    return { result, cached: response.headers.get('X-Simulation-Cache') === 'HIT' };
  })();
  pendingSimulations.set(key, request);
  const clearPending = () => {
    if (pendingSimulations.get(key) === request) {
      pendingSimulations.delete(key);
    }
  };
  request.then(clearPending, clearPending);
  return request;
}

function scheduleSimulation() {
  simulationVersion += 1;
  clearTimeout(simulationTimer);
  statusElement.classList.remove('error');
  statusElement.textContent = 'Parameters gewijzigd; simulatie wordt voorbereid...';
  simulationTimer = setTimeout(simulate, 250);
}

async function simulate() {
  const version = ++simulationVersion;
  const parameters = currentParameters();
  const key = simulationKey(parameters);
  if (simulationCache.has(key)) {
    if (version === simulationVersion) {
      render(simulationCache.get(key), true);
    }
    return;
  }
  statusElement.classList.remove('error');
  statusElement.textContent = 'Simulatie loopt...';
  try {
    const { result, cached } = await requestSimulation(parameters, key);
    if (version === simulationVersion) {
      render(result, cached);
    }
  } catch (error) {
    if (version === simulationVersion) {
      statusElement.classList.add('error');
      statusElement.textContent = `Fout: ${error.message}`;
    }
  }
}

function render(result, fromCache = false) {
  const periods = result.data[0].length - 2;
  statusElement.classList.remove('error');
  statusElement.textContent = `Simulatie klaar: ${periods} perioden${fromCache ? ' · uit cache' : ''}.`;
  chartsElement.replaceChildren();
  for (const variable of chartVariables) {
    const index = result.variables.indexOf(variable);
    if (index !== -1) {
      chartsElement.appendChild(createChart(variable, result.data[index]));
    }
  }
}

function createSvgElement(tag, attributes = {}) {
  const element = document.createElementNS('http://www.w3.org/2000/svg', tag);
  for (const [name, value] of Object.entries(attributes)) {
    element.setAttribute(name, value);
  }
  return element;
}

function formatTick(value, span) {
  const magnitude = Math.max(Math.abs(value), span);
  if (magnitude >= 100) return value.toFixed(0);
  if (magnitude >= 10) return value.toFixed(1);
  if (magnitude >= 1) return value.toFixed(2);
  if (magnitude >= 0.1) return value.toFixed(3);
  if (magnitude >= 0.01) return value.toFixed(4);
  if (magnitude >= 0.001) return value.toFixed(5);
  return value.toExponential(1);
}

function createChart(name, values) {
  const definition = variableDefinitions[name];
  const width = 640;
  const height = 240;
  const marginLeft = 66;
  const marginRight = 20;
  const marginTop = 18;
  const marginBottom = 34;
  const minimum = Math.min(...values);
  const maximum = Math.max(...values);
  const span = maximum - minimum || 1;
  const plotWidth = width - marginLeft - marginRight;
  const plotHeight = height - marginTop - marginBottom;
  const xStep = plotWidth / (values.length - 1);
  const yOf = (value) => marginTop + (1 - (value - minimum) / span) * plotHeight;
  const points = values.map((value, index) => {
    const x = marginLeft + index * xStep;
    return `${x},${yOf(value)}`;
  }).join(' ');
  const card = document.createElement('article');
  card.className = 'chart';
  const heading = document.createElement('div');
  heading.className = 'chart-heading';
  const title = document.createElement('h3');
  title.textContent = `${name} · ${definition.label}`;
  const info = createInfoBox(
    `${name} · ${definition.label}`,
    definition.description,
    `Uitleg over ${name}: ${definition.label}`
  );
  heading.append(title, info);
  const svg = createSvgElement('svg', {
    viewBox: `0 0 ${width} ${height}`,
    role: 'img',
    'aria-label': `${name}: ${definition.label} over ${values.length - 2} perioden`
  });
  const yAxis = createSvgElement('line', {
    x1: marginLeft, y1: marginTop, x2: marginLeft, y2: height - marginBottom,
    class: 'chart-axis'
  });
  const xAxis = createSvgElement('line', {
    x1: marginLeft, y1: height - marginBottom, x2: width - marginRight, y2: height - marginBottom,
    class: 'chart-axis'
  });
  svg.append(yAxis, xAxis);
  const tickCount = 4;
  for (let i = 0; i <= tickCount; i++) {
    const fraction = i / tickCount;
    const value = minimum + fraction * span;
    const y = yOf(value);
    const grid = createSvgElement('line', {
      x1: marginLeft, y1: y, x2: width - marginRight, y2: y,
      class: 'chart-grid'
    });
    const tick = createSvgElement('text', {
      x: marginLeft - 8, y: y + 4,
      class: 'chart-text',
      'text-anchor': 'end'
    });
    tick.textContent = formatTick(value, span);
    svg.append(grid, tick);
  }
  const line = createSvgElement('polyline', {
    points,
    class: 'chart-line'
  });
  svg.append(line);
  const periodStart = createSvgElement('text', {
    x: marginLeft, y: height - 10, class: 'chart-text'
  });
  periodStart.textContent = 'periode 0';
  const periodEnd = createSvgElement('text', {
    x: width - marginRight, y: height - 10,
    class: 'chart-text', 'text-anchor': 'end'
  });
  periodEnd.textContent = `periode ${values.length - 2}`;
  svg.append(periodStart, periodEnd);
  card.append(heading, svg);
  return card;
}

document.getElementById('reset').addEventListener('click', () => {
  for (const input of controlsElement.querySelectorAll('input[data-parameter]')) {
    const definition = parameterDefinitions.find(item => item.key === input.dataset.parameter);
    input.value = definition.value;
    input.closest('.control').querySelector('output').textContent = input.value;
  }
  scheduleSimulation();
});

buildControls();
buildScenarioButtons();
simulate();
