"""One-time products of Hordefall Protocol on Play, shaped like a sibling product; Google converts the USD price.

    python -X utf8 tools/play/make_products.py --dry           prints the converted prices, writes nothing
    python -X utf8 tools/play/make_products.py --create        creates and activates (owner approval first)
Product ids after the flag limit the run. The ids and contents match mobile/src/market.gd.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import play

PKG = play.DEFAULT_PACKAGE
SRC_PKG, SRC_ID = 'com.apps.winka.handydocs', 'handy_docs_pro'
# id, USD, en title, en text, vi title, vi text
GOODS = [
    ('hordefall_noads', '2.99', 'Remove ads', 'No more interstitial ads. Ad rewards come at once.', 'Gỡ quảng cáo', 'Không còn quảng cáo xen kẽ. Quà quảng cáo nhận ngay.'),
    ('hordefall_starter', '1.99', 'Starter pack', '60 gems and 2,000 scrap. One-time purchase.', 'Gói khởi đầu', '60 kim cương và 2.000 phế liệu. Mua một lần.'),
    ('hordefall_hero_pack', '4.99', 'Sharpshooter pack', 'The Sharpshooter hero and 100 gems (200 more if already unlocked).', 'Gói Bắn Tỉa', 'Tướng Bắn Tỉa và 100 kim cương (đã có tướng: thêm 200).'),
    ('hordefall_gems_s', '0.99', 'Bag of gems', '30 gems.', 'Túi kim cương', '30 kim cương.'),
    ('hordefall_gems_m', '4.99', 'Chest of gems', '180 gems.', 'Hòm kim cương', '180 kim cương.'),
    ('hordefall_gems_l', '9.99', 'Hoard of gems', '400 gems.', 'Kho kim cương', '400 kim cương.'),
    ('hordefall_gems_xl', '19.99', 'Mountain of gems', '900 gems.', 'Núi kim cương', '900 kim cương.'),
]


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    dry, create = '--dry' in sys.argv, '--create' in sys.argv
    if dry == create:
        sys.exit(__doc__)
    only = [a for a in sys.argv[1:] if not a.startswith('--')]
    api = play.service()
    m = api.monetization().onetimeproducts()
    src = m.get(packageName=SRC_PKG, productId=SRC_ID).execute()
    version = src.get('regionsVersion', {}).get('version', '2026/01')
    # price conversion needs an app that exists; before ours is created a dry run borrows a sister app (read only)
    convert_pkg = 'com.apps.winka.piratefury' if dry else PKG
    for pid, usd, en_t, en_d, vi_t, vi_d in GOODS:
        if only and pid not in only:
            continue
        units, cents = usd.split('.')
        conv = api.monetization().convertRegionPrices(packageName=convert_pkg, body={'price': {'currencyCode': 'USD', 'units': units, 'nanos': int(cents) * 10_000_000}}).execute()
        by_region, other = conv.get('convertedRegionPrices', {}), conv.get('convertedOtherRegionsPrice', {})
        body = {k: json.loads(json.dumps(v)) for k, v in src.items() if k in ('listings', 'purchaseOptions', 'taxAndComplianceSettings')}
        body.update(packageName=PKG, productId=pid)
        for l in body['listings']:
            vi = l['languageCode'].startswith('vi')
            l['title'], l['description'] = (vi_t, vi_d) if vi else (en_t, en_d)
            l.pop('benefits', None)
        missing = []
        for o in body['purchaseOptions']:
            o.pop('state', None)
            for c in o.get('regionalPricingAndAvailabilityConfigs', []):
                r = by_region.get(c['regionCode'])
                if r:
                    c['price'] = r['price']
                else:
                    missing.append(c['regionCode'])
            if 'newRegionsConfig' in o and other:
                for k in ('usdPrice', 'eurPrice'):
                    o['newRegionsConfig'][k] = other.get(k, o['newRegionsConfig'].get(k))

        def price_of(code):
            for c in body['purchaseOptions'][0]['regionalPricingAndAvailabilityConfigs']:
                if c['regionCode'] == code:
                    p = c['price']
                    return '%s%s %s' % (p.get('units', '0'), '.%02d' % (p['nanos'] // 10_000_000) if p.get('nanos') else '', p['currencyCode'])
        print(pid, '| US', price_of('US'), '| VN', price_of('VN'), '| JP', price_of('JP'), '| not converted:', missing[:4], '| langs', [l['languageCode'] for l in body['listings']])
        if dry:
            continue
        r = m.patch(packageName=PKG, productId=pid, allowMissing=True, updateMask='listings,purchaseOptions,taxAndComplianceSettings', regionsVersion_version=version, body=body).execute()
        for o in r['purchaseOptions']:
            m.purchaseOptions().batchUpdateStates(packageName=PKG, productId=pid, body={'requests': [{'activatePurchaseOptionRequest': {'packageName': PKG, 'productId': pid, 'purchaseOptionId': o['purchaseOptionId']}}]}).execute()
        print('  created and activated')


if __name__ == '__main__':
    main()
