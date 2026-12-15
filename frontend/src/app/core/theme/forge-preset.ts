import { definePreset } from '@primeuix/themes';
import Aura from '@primeuix/themes/aura';

/**
 * Thème PrimeNG de ForgeRoster : Aura, recoloré avec la charte.
 * Les valeurs reprennent les tokens de src/styles/_tokens.scss.
 * L'application est uniquement en mode sombre (classe .app-dark sur <html>).
 */
export const ForgePreset = definePreset(Aura, {
  semantic: {
    // Rouge d'action. Le 500 est la couleur de la charte, les autres nuances en sont dérivées.
    primary: {
      50: '#fbebec',
      100: '#f4c9cb',
      200: '#e99a9d',
      300: '#dc6a6f',
      400: '#cc3e44',
      500: '#b01e23',
      600: '#9a1a1f',
      700: '#8e171b',
      800: '#6e1215',
      900: '#520d10',
      950: '#33080a',
    },
    focusRing: {
      width: '2px',
      style: 'solid',
      color: '#c9a24a',
      offset: '2px',
    },
    colorScheme: {
      dark: {
        // Gris chauds de la charte : 950 = fond, 900 = panneau, 700 = bordure, 600 = bordure de champ.
        surface: {
          0: '#ffffff',
          50: '#f2eee6',
          100: '#e3ded5',
          200: '#c9c3b8',
          300: '#a39e95',
          400: '#8a8680',
          500: '#6b655d',
          600: '#4a4640',
          700: '#2e2b27',
          800: '#24221f',
          900: '#1b1a18',
          950: '#121110',
        },
        primary: {
          color: '#b01e23',
          contrastColor: '#ffffff',
          hoverColor: '#8e171b',
          activeColor: '#6e1215',
        },
        highlight: {
          background: 'rgba(201, 162, 74, 0.16)',
          focusBackground: 'rgba(201, 162, 74, 0.24)',
          color: '#f2eee6',
          focusColor: '#f2eee6',
        },
        text: {
          color: '{surface.50}',
          hoverColor: '{surface.0}',
          mutedColor: '{surface.300}',
          hoverMutedColor: '{surface.200}',
        },
      },
    },
  },
});
