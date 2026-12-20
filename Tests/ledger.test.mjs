import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import vm from 'node:vm'

const html = readFileSync(new URL('../Resources/index.html', import.meta.url), 'utf8')
const script = html.split('<script>')[1].split('</script>')[0]

function ledger() {
  const noop = () => {}
  const document = {
    body: {}, addEventListener: noop, querySelectorAll: () => [],
    getElementById: () => ({ addEventListener: noop })
  }
  const context = vm.createContext({
    document, setInterval: noop,
    window: { addEventListener: noop, webkit: { messageHandlers: { local: { postMessage: noop } } } },
    MutationObserver: class { observe() {} }
  })
  vm.runInContext(script, context)
  return expression => vm.runInContext(expression, context)
}

test('Vietnamese amounts and dates', () => {
  const run = ledger()
  for (const [text, value] of [['35k',35000], ['1,2 triệu',1200000], ['2tr5',2500000], ['10/03/2027 nhận 900.000đ',900000]]) {
    assert.deepEqual(Array.from(run('amounts41(' + JSON.stringify(text) + ')')), [value])
  }
})

test('month-end schedules preserve the original day', () => {
  const run = ledger()
  assert.deepEqual(Array.from(run("scheduledMonths('2028-01-31','2028-03-31',31)")),
    ['2028-01-31','2028-02-29','2028-03-31'])
})

test('pending items change projections only, transfers preserve total cash', () => {
  const run = ledger()
  run(`
    accounts=defaults()
    rows=[{t:'in',c:'Thu khác',d:today(),a:100000,n:'Test',from:'cash'},
          {t:'transfer',c:'Chuyển tiền',d:today(),a:20000,n:'',from:'cash',to:'bank'}]
    plans=[{t:'out',c:'Ăn uống',d:shift41(1),a:10000,n:'Test',account:'bank'}]
    validate(pack(rows,accounts))
  `)
  assert.equal(run("balanceOf('cash')"),80000)
  assert.equal(run("balanceOf('bank')"),20000)
  assert.equal(run('balanceOf()'),100000)
  assert.equal(run('forecast(today()).total'),100000)
  assert.equal(run('forecast(shift41(1)).total'),90000)
})
