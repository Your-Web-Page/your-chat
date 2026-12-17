const DEFAULT_BRAND_NAME = 'Your Chat';

// Matches the product name but leaves URLs, emails, and identifier-like names
// such as "app.chatwoot.com" or "X-Chatwoot-Client-Version" unchanged.
const BRAND_PATTERN =
  /(?<![A-Za-z0-9._@/-])((?:your\s+)?)chatwoot(?![A-Za-z0-9_@/-]|\.[A-Za-z])/gi;

export const resolveBrandName = () => {
  const configuredName =
    typeof window !== 'undefined' &&
    window.globalConfig &&
    window.globalConfig.INSTALLATION_NAME;
  return configuredName || DEFAULT_BRAND_NAME;
};

export const localizeBrandText = (text, brandName = resolveBrandName()) => {
  if (typeof text !== 'string') return text;

  const coreName = brandName.replace(/^your\s+/i, '');
  return text.replace(BRAND_PATTERN, (match, leading) =>
    leading ? `${leading}${coreName}` : brandName
  );
};

const localizeBrandValue = (value, brandName) => {
  if (typeof value === 'string') {
    value = localizeBrandText(value, brandName);
  } else if (Array.isArray(value)) {
    value.forEach((item, index) => {
      value[index] = localizeBrandValue(item, brandName);
    });
  } else if (value && typeof value === 'object') {
    Object.keys(value).forEach(key => {
      value[key] = localizeBrandValue(value[key], brandName);
    });
  }
  return value;
};

export const localizeBrandMessages = (
  messages,
  brandName = resolveBrandName()
) => localizeBrandValue(messages, brandName);
