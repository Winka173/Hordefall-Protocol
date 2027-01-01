import csv, sys
src, out = 'F:/ship-work/release/data_safety_account.csv', 'store/play/data_safety.csv'
rows = list(csv.reader(open(src, encoding='utf-8-sig', newline='')))
want = {('PSL_DATA_TYPES_FINANCIAL','PSL_PURCHASE_HISTORY')}
K = 'PSL_DATA_USAGE_RESPONSES:PSL_PURCHASE_HISTORY:'
want |= {(K+'PSL_DATA_USAGE_COLLECTION_AND_SHARING','PSL_DATA_USAGE_ONLY_COLLECTED'),
         (K+'DATA_USAGE_USER_CONTROL','PSL_DATA_USAGE_USER_CONTROL_OPTIONAL'),
         (K+'DATA_USAGE_COLLECTION_PURPOSE','PSL_APP_FUNCTIONALITY')}
hit = set()
for r in rows:
    if (r[0], r[1]) in want: r[2] = 'true'; hit.add((r[0], r[1]))
    if r[0] == 'PSL_DATA_USAGE_RESPONSES:PSL_PURCHASE_HISTORY:PSL_DATA_USAGE_EPHEMERAL': r[2] = 'false'; print('ephemeral row set false')
    r[2] = r[2].replace('/games/pirate-fury/', '/games/hordefall-protocol/')
for w in want - hit: print('MISSING', w)
csv.writer(open(out, 'w', encoding='utf-8', newline='')).writerows(rows)
print(len(rows), 'rows')
