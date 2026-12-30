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
    key: 'pi2',
    label: 'Klimaatschadeparameter',
    symbol: 'π₂',
    min: 0.0001,
    max: 0.005,
    step: 0.0001,
    value: 0.00236,
    description: 'Sterkte van de niet-lineaire klimaatschade. In het model bepaalt π₂ samen met de temperatuur de TFP-verliesfunctie D = π₁T_a² + π₂T_a⁴.'
  },
  {
    key: 'kappa',
    label: 'Emissiecoëfficient',
    symbol: 'κ',
    min: 0.001,
    max: 0.10,
    step: 0.001,
    value: 0.02,
    description: 'Hoeveel CO₂ per eenheid dirty energy wordt uitgestoten in het model.'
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
    key: 'tax_shock',
    label: 'Koolstofbelasting',
    symbol: 'tax',
    min: 0.0,
    max: 0.20,
    step: 0.005,
    value: 0.05,
    description: 'Permanente koolstofbelasting in de simulatie. Een waarde van 0,05 komt in de modelformulering overeen met 5%.'
  }
];

const variableDefinitions = {
  K: {
    label: 'Kapitaalvoorraad',
    description: 'De voorraad kapitaal die wordt gebruikt in de productie. Investeringen bouwen deze voorraad op en depreciatie laat haar afnemen.'
  },
  Y: {
    label: 'BBP / productie',
    description: 'Totale productie in het model, bepaald door technologie, kapitaal, arbeid en energie.'
  },
  C: {
    label: 'Consumentconsumptie',
    description: 'Consumptie van het representatieve huishouden.'
  },
  E_d: {
    label: 'Dirty energy',
    description: 'De vervuilende energiebron. De koolstofbelasting verlaagt dit aandeel via de clean/dirty elasticiteit.'
  },
  CO2_a: {
    label: 'CO₂ in de atmosfeer',
    description: 'CO₂-concentratie in de atmosfeer als afwijking van het pre-industriële niveau. Emissies uit dirty energy verhogen deze stock.'
  },
  T_a: {
    label: 'Atmosferische temperatuur',
    description: 'Temperatuuranomalie in de atmosfeer. Zij reageert op CO₂ in de atmosfeer en op warmte-uitwisseling met de diepzee.'
  },
  G: {
    label: 'Overheidsconsumptie',
    description: 'Overheidsconsumptie in het model. De koolstofinkomsten worden volledig als overheidsconsumptie besteed: G = tax × E_d.'
  }
};

const chartVariables = ['K', 'Y', 'C', 'E_d', 'CO2_a', 'T_a', 'G'];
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

function createChart(name, values) {
  const definition = variableDefinitions[name];
  const width = 640;
  const height = 240;
  const margin = 42;
  const minimum = Math.min(...values);
  const maximum = Math.max(...values);
  const span = maximum - minimum || 1;
  const xStep = (width - 2 * margin) / (values.length - 1);
  const points = values.map((value, index) => {
    const x = margin + index * xStep;
    const y = height - margin - ((value - minimum) / span) * (height - 2 * margin);
    return `${x},${y}`;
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
  const axis = createSvgElement('line', {
    x1: margin,
    y1: height - margin,
    x2: width - margin,
    y2: height - margin,
    class: 'chart-axis'
  });
  const line = createSvgElement('polyline', {
    points,
    class: 'chart-line'
  });
  const minimumText = createSvgElement('text', {
    x: margin,
    y: height - 8,
    class: 'chart-text'
  });
  minimumText.textContent = minimum.toFixed(5);
  const maximumText = createSvgElement('text', {
    x: width - margin,
    y: margin - 8,
    class: 'chart-text',
    'text-anchor': 'end'
  });
  maximumText.textContent = maximum.toFixed(5);
  const periodText = createSvgElement('text', {
    x: width - margin,
    y: height - 8,
    class: 'chart-text',
    'text-anchor': 'end'
  });
  periodText.textContent = `periode ${values.length - 2}`;
  svg.append(axis, line, minimumText, maximumText, periodText);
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
simulate();
