import { ApplicationConfig, provideBrowserGlobalErrorListeners } from '@angular/core';
import { provideRouter } from '@angular/router';
import { providePrimeNG } from 'primeng/config';
import { routes } from './app.routes';
import { PRIMENG_LICENSE } from './core/primeng-license.generated';
import { ForgePreset } from './core/theme/forge-preset';

export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideRouter(routes),
    providePrimeNG({
      license: PRIMENG_LICENSE || undefined,
      theme: { preset: ForgePreset, options: { darkModeSelector: '.app-dark' } },
    }),
  ],
};
