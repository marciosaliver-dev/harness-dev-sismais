/** Design System — preset do Tailwind
 *  Uso:  module.exports = { presets: [require('./tailwind.preset.js')], ... }
 *  Troque os valores de `colors` e `fontFamily` pela sua marca. */

module.exports = {
  theme: {
    extend: {
      colors: {
        primary: {
          DEFAULT: '#10293F',
          soft: '#1B3D59',
        },
        secondary: {
          DEFAULT: '#45E5E5',
          soft: '#A6F2F2',
        },
        accent: '#FFB800',
        ink: {
          DEFAULT: '#1A2632',
          muted: '#5A6B7A',
        },
        surface: {
          DEFAULT: '#FFFFFF',
          alt: '#F5F8FA',
        },
        line: '#E1E8ED',
        success: '#0E9F6E',
        warning: '#F59E0B',
        danger: '#DC2626',
      },
      fontFamily: {
        title: ['Poppins', 'system-ui', 'sans-serif'],
        body: ['Inter', 'system-ui', 'sans-serif'],
      },
      fontSize: {
        caption: ['0.875rem', { lineHeight: '1.5' }],
        body: ['1.125rem', { lineHeight: '1.5' }],
        section: ['1.5rem', { lineHeight: '1.2' }],
        page: ['1.875rem', { lineHeight: '1.2' }],
        kpi: ['2.875rem', { lineHeight: '1.1' }],
      },
      borderRadius: {
        DEFAULT: '8px',
        lg: '16px',
      },
      boxShadow: {
        card: '0 2px 12px rgba(16, 41, 63, 0.08)',
      },
      minHeight: {
        tap: '40px',
      },
    },
  },
}
