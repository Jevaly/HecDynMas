const parameterDefinitions = [
  { key: 'beta', label: 'Beta', min: 0.90, max: 0.99, step: 0.001, value: 0.95 },
  { key: 'capital_share', label: 'Kapitaalaandeel', min: 0.20, max: 0.50, step: 0.01, value: 0.33 },
  { key: 'delta_k', label: 'Depreciatie', min: 0.02, max: 0.15, step: 0.005, value: 0.08 },
  { key: 'kappa', label: 'Emissiecoëfficient', min: 0.001, max: 0.10, step: 0.001, value: 0.02 },
  { key: 'pi2', label: 'Damageparameter', min: 0.0001, max: 0.005, step: 0.0001, value: 0.00236 },
  { key: 'phi_0', label: 'Dirty energy-aandeel', min: 0.10, max: 0.90, step: 0.05, value: 0.5 },
  { key: 'elasticity_e', label: 'Clean/dirty elasticiteit', min: 0.5, max: 5.0, step: 0.1, value: 2.0 },
  { key: 'tax_shock', label: 'Koolstofbelasting', min: 0.0, max: 0.20, step: 0.005, value: 0.05 }
];

const chartVariables = ['K', 'Y', 'C', 'E_d', 'CO2_a', 'T_a', 'G'];
const controlsElement = document.getElementById('controls');
const statusElement = document.getElementById('status');
const chartsElement = document.getElementById('charts');
let simulationTimer;

function buildControls() {
  controlsElement.replaceChildren();
  for (const definition of parameterDefinitions) {
    const label = document.createElement('label');
    label.className = 'control';
    const title = document.createElement('span');
    title.textContent = definition.label;
    const output = document.createElement('output');
    output.textContent = definition.value;
    const input = document.createElement('input');
    input.type = 'range';
    input.min = definition.min;
    input.max = definition.max;
    input.step = definition.step;
    input.value = definition.value;
    input.dataset.parameter = definition.key;
    input.addEventListener('input', () => {
      output.textContent = input.value;
      scheduleSimulation();
    });
    label.append(title, output, input);
    controlsElement.appendChild(label);
  }
}

function currentParameters() {
  const parameters = {};
  for (const input of controlsElement.querySelectorAll('input[data-parameter]')) {
    parameters[input.dataset.parameter] = Number(input.value);
  }
  return parameters;
}

function scheduleSimulation() {
  clearTimeout(simulationTimer);
  simulationTimer = setTimeout(simulate, 250);
}

async function simulate() {
  statusElement.classList.remove('error');
  statusElement.textContent = 'Simulatie loopt...';
  try {
    const response = await fetch('/api/simulate', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(currentParameters())
    });
    const result = await response.json();
    if (!response.ok) {
      throw new Error(result.error || `HTTP ${response.status}`);
    }
    render(result);
  } catch (error) {
    statusElement.classList.add('error');
    statusElement.textContent = `Fout: ${error.message}`;
  }
}

function render(result) {
  const periods = result.data[0].length - 2;
  statusElement.textContent = `Simulatie klaar: ${periods} perioden.`;
  chartsElement.replaceChildren();
  for (const variable of chartVariables) {
    const index = result.variables.indexOf(variable);
    if (index !== -1) {
      chartsElement.appendChild(createChart(variable, result.data[index]));
    }
  }
}

function createChart(name, values) {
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
  const title = document.createElement('h3');
  title.textContent = name;
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  svg.setAttribute('viewBox', `0 0 ${width} ${height}`);
  svg.setAttribute('role', 'img');
  const axis = document.createElementNS('http://www.w3.org/2000/svg', 'line');
  axis.setAttribute('x1', margin);
  axis.setAttribute('y1', height - margin);
  axis.setAttribute('x2', width - margin);
  axis.setAttribute('y2', height - margin);
  axis.setAttribute('stroke', '#8a949e');
  const line = document.createElementNS('http://www.w3.org/2000/svg', 'polyline');
  line.setAttribute('points', points);
  line.setAttribute('fill', 'none');
  line.setAttribute('stroke', '#1f6feb');
  line.setAttribute('stroke-width', '2');
  const minimumText = document.createElementNS('http://www.w3.org/2000/svg', 'text');
  minimumText.setAttribute('x', margin);
  minimumText.setAttribute('y', height - 8);
  minimumText.textContent = minimum.toFixed(5);
  const maximumText = document.createElementNS('http://www.w3.org/2000/svg', 'text');
  maximumText.setAttribute('x', width - margin);
  maximumText.setAttribute('y', margin - 8);
  maximumText.setAttribute('text-anchor', 'end');
  maximumText.textContent = maximum.toFixed(5);
  const periodText = document.createElementNS('http://www.w3.org/2000/svg', 'text');
  periodText.setAttribute('x', width - margin);
  periodText.setAttribute('y', height - 8);
  periodText.setAttribute('text-anchor', 'end');
  periodText.textContent = `periode ${values.length - 2}`;
  svg.append(axis, line, minimumText, maximumText, periodText);
  card.append(title, svg);
  return card;
}

document.getElementById('reset').addEventListener('click', () => {
  for (const input of controlsElement.querySelectorAll('input[data-parameter]')) {
    const definition = parameterDefinitions.find(item => item.key === input.dataset.parameter);
    input.value = definition.value;
    input.dispatchEvent(new Event('input'));
  }
});

buildControls();
simulate();
