-- 0054 新增的「信用卡繳費」(17) 與 0059 新增的「捐款」「回饋」排序重疊。
-- 預設排序改為：捐款 16、其他收入 17、回饋 18、信用卡繳費 19、未分類 20；只調整仍為預設值的分類。
UPDATE classification_categories
SET sort_order = 19, updated_at = '2026-11-29T00:00:00.000Z'
WHERE id = 'card-payment' AND is_system = 1 AND sort_order = 17;

UPDATE classification_categories
SET sort_order = 20, updated_at = '2026-11-29T00:00:00.000Z'
WHERE id = 'other' AND is_system = 1 AND sort_order IN (18, 19)
  AND EXISTS (SELECT 1 FROM classification_categories WHERE id = 'card-payment');

-- 0059 的「信用卡繳款入帳」規則 (priority 107) 比 0054 的信用卡繳費規則 (106) 優先，
-- 會把繳款入帳歸回「轉帳」；有信用卡繳費分類時改歸該分類，仍排除統計。
UPDATE classification_rules
SET category_id = 'card-payment',
    updated_at = '2026-11-29T00:00:00.000Z'
WHERE id = 'system:bank:card-payment-received'
  AND category_id = 'transfer'
  AND EXISTS (SELECT 1 FROM classification_categories WHERE id = 'card-payment');
