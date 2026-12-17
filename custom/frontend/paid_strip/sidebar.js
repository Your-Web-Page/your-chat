const HIDDEN_TOP_LEVEL = new Set(['Captain']);

const HIDDEN_CHILDREN = new Set([
  'Reports SLA',
  'Settings Audit Logs',
  'Settings Billing',
  'Settings Copilot',
  'Settings Custom Roles',
  'Settings Sla',
]);

const BLOCKED_ROUTE = /^(billing_|captain_|copilot_|sla_|auditlogs?|custom_roles?)/;

const routeName = item => item?.to?.name || item?.to?.path || '';

const isHidden = (item, hiddenNames) =>
  hiddenNames.has(item.name) ||
  BLOCKED_ROUTE.test(String(routeName(item)));

export function filterPaidSidebarItems(items = []) {
  return items
    .filter(item => !isHidden(item, HIDDEN_TOP_LEVEL))
    .map(item => {
      if (!item.children) return item;
      return {
        ...item,
        children: item.children.filter(
          child => !isHidden(child, HIDDEN_CHILDREN)
        ),
      };
    });
}
