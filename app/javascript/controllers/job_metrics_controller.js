import { Controller } from "stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static values = { data: Array }

  connect() {
    if (this.chart) this.chart.destroy()
    const ctx = this.element.getContext('2d')
    const jobNames = [...new Set(this.dataValue.map(j => j.job_name))]
    const colors = ["#007bff", "#28a745", "#ffc107", "#dc3545", "#6f42c1"]
    const datasets = jobNames.map((job, idx) => {
      const jobData = this.dataValue.filter(j => j.job_name === job)
      return {
        label: job,
        data: jobData.map(j => ({ x: j.started_at, y: j.duration })),
        borderColor: colors[idx % colors.length],
        backgroundColor: colors[idx % colors.length] + '20',
        tension: 0.1
      }
    })
    this.chart = new Chart(ctx, {
      type: 'line',
      data: { datasets },
      options: {
        parsing: false,
        plugins: {
          legend: { display: true },
          tooltip: { enabled: true }
        },
        scales: {
          x: { type: 'time', time: { unit: 'minute' }, title: { display: true, text: 'Started At' } },
          y: { title: { display: true, text: 'Duration (s)' } }
        }
      }
    })
  }

  disconnect() {
    if (this.chart) this.chart.destroy()
  }
} 