const CLERK_PUBLISHABLE_KEY = document.querySelector('meta[name="clerk-publishable-key"]')?.content;

async function loadClerk() {
  if (!CLERK_PUBLISHABLE_KEY) return;

  const clerkDomain = atob(CLERK_PUBLISHABLE_KEY.split('_')[2]).slice(0, -1);

  // Step 1 - load UI bundle
  await new Promise((resolve, reject) => {
    const uiScript = document.createElement('script');
    uiScript.src = `https://${clerkDomain}/npm/@clerk/ui@1/dist/ui.browser.js`;
    uiScript.async = true;
    uiScript.crossOrigin = 'anonymous';
    uiScript.onload = resolve;
    uiScript.onerror = () => reject(new Error('Failed to load Clerk UI bundle'));
    document.head.appendChild(uiScript);
  });

  // Step 2 - load clerk.browser.js
  await new Promise((resolve, reject) => {
    const clerkScript = document.createElement('script');
    clerkScript.src = `https://${clerkDomain}/npm/@clerk/clerk-js@6/dist/clerk.browser.js`;
    clerkScript.setAttribute('data-clerk-publishable-key', CLERK_PUBLISHABLE_KEY);
    clerkScript.async = true;
    clerkScript.crossOrigin = 'anonymous';
    clerkScript.onload = resolve;
    clerkScript.onerror = () => reject(new Error('Failed to load Clerk'));
    document.head.appendChild(clerkScript);
  });

  // Step 3 - initialize Clerk with UI components
  await window.Clerk.load({
    ui: { ClerkUI: window.__internal_ClerkUICtor }
  });

  const authDiv = document.getElementById('clerk-auth');

  if (window.Clerk.user) {
    const userButton = document.createElement('div');
    authDiv.appendChild(userButton);
    window.Clerk.mountUserButton(userButton);

    const token = await window.Clerk.session.getToken();
    document.cookie = `__session=${token}; path=/`;

    if (!document.cookie.includes('clerk_reloaded')) {
      document.cookie = 'clerk_reloaded=1; path=/';
      window.location.reload();
    }
  } else {
    document.cookie = 'clerk_reloaded=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/';

    authDiv.innerHTML = `
      <button class="btn btn-outline-light btn-sm me-2" id="sign-in-btn">Sign In</button>
      <button class="btn btn-primary btn-sm" id="sign-up-btn">Sign Up</button>
    `;

    document.getElementById('sign-in-btn').addEventListener('click', () => window.Clerk.openSignIn());
    document.getElementById('sign-up-btn').addEventListener('click', () => window.Clerk.openSignUp());
  }

  const voteBtn = document.getElementById('vote-signin-btn');
  if (voteBtn) {
    voteBtn.disabled = false;
    voteBtn.addEventListener('click', async () => {
      if (window.Clerk.user) {
        const token = await window.Clerk.session.getToken();
        document.cookie = `__session=${token}; path=/`;
        document.cookie = 'clerk_reloaded=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/';
        window.location.reload();
      } else {
        window.Clerk.openSignIn();
      }
    });
  }
}

document.addEventListener('DOMContentLoaded', loadClerk);
