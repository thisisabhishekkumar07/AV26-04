export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}"
  ],
  theme: {
    extend: {
      boxShadow: {
        glow: "0 24px 120px rgba(60, 135, 80, 0.16)"
      },
      colors: {
        agriGreen: "#0F3E29",
        agriGold: "#DDB55B",
        agriSand: "#F5E8D7",
        agriSky: "#83C8E3"
      },
      backgroundImage: {
        sunrise: "radial-gradient(circle at top, rgba(195, 233, 242, 0.38), transparent 45%), linear-gradient(180deg, #E8F7F8 0%, #F8F0E6 42%, #F1ECDF 100%)"
      }
    }
  },
  plugins: []
}
