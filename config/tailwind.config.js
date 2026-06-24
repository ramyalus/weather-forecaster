// config/tailwind.config.js
module.exports = {
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,html,html.erb}' // Explains where your HTML views live
  ],
  theme: {
    extend: {},
  },
  plugins: []
}