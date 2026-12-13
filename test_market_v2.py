import json
import unittest
from datetime import date
import market_v2 as v
import signals_v2 as s


class TestDashboard(unittest.TestCase):
    def setUp(self):
        self.p,self.m,self.d=v.example()
        self.base=json.loads(v.read(v.ROOT/'targets.json'))
        self.policy=json.loads(v.read(v.ROOT/'drawdown_policy.json'))

    def render(self):
        return v.build(self.p,self.m,self.d,self.base,self.policy,True)

    def test_no_private_fields(self):
        self.p['today_trades']=['PRIVATE_MARKER']
        out=self.render()
        self.assertNotIn('PRIVATE_MARKER',out)
        self.assertNotIn('@@',out)
        self.assertIn('模拟数据',out)

    def test_wrong_session(self):
        self.d['as_of']='2024-01-01'
        self.assertRaises(ValueError,self.render)

    def test_bad_bar(self):
        self.m['DEMO']['a'][-1][2]=0
        self.assertRaises(ValueError,self.render)

    def test_partial(self):
        del self.m['VXUS']
        self.assertRaises(ValueError,self.render)

    def test_indicators(self):
        bars=self.m['SPYM']['a']
        r=v.indicators(bars,self.p['as_of'])['a'][-1]
        self.assertAlmostEqual(r[6],sum(b[4] for b in bars[-20:])/20,4)
        self.assertTrue(r[8]<=r[6]<=r[7] and 0<=r[10]<=100)

    def test_option_dates(self):
        page='IV rank is 51, 30-day volatility of 40.4%. Put/call volume ratio was 0.88 on Mar 28, 2025.'
        self.assertEqual(s.options(page,date(2025,3,28))['pc'],.88)
        self.assertRaises(ValueError,s.options,page,date(2025,3,27))

    def test_breadth(self):
        raw='March 28, 2025, 1,200 NYSE, Nasdaq and NYSE American stocks rose and 900 fell. 12 made new 52-week highs and 5 new lows.'
        self.assertEqual(s.breadth(raw,date(2025,3,28))['up'],1200)


if __name__=='__main__':
    unittest.main()

