import { Controller } from "stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static values = { data: Object }

  connect() {
    if (this.chart) this.chart.destroy()
    const ctx = this.element.getContext('2d')
    const datasets = []
    const colors = ["#00bcd4", "#8bc34a", "#ffeb3b", "#f44336", "#3f51b5"]
    let colorIndex = 0
    for (const [variable, forecasts] of Object.entries(this.dataValue)) {
      if (forecasts.length > 0) {
        datasets.push({
          label: variable,
          data: forecasts.map(f => ({ x: f.forecast_date, y: f.forecast_value })),
          borderColor: colors[colorIndex % colors.length],
          backgroundColor: colors[colorIndex % colors.length] + '20',
          tension: 0.1
        })
        colorIndex++
      }
    }
    this.chart = new Chart(ctx, {
      type: 'line',
      data: {
        datasets
      },
      options: {
        parsing: false,
        plugins: {
          legend: { display: true },
          tooltip: { enabled: true }
        },
        scales: {
          x: { type: 'time', time: { unit: 'day' }, title: { display: true, text: 'Forecast Date' } },
          y: { title: { display: true, text: 'Forecast Value' } }
        }
      }
    })
  }

  disconnect() {
    if (this.chart) this.chart.destroy()
  }
} 