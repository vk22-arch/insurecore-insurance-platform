import {test} from 'node:test'; import assert from 'node:assert/strict'; import {premium,canTransition} from './domain';
test('premium uses annual rate and term with cent rounding',()=>assert.equal(premium(100000,0.0125,12),'1250.00'));
test('premium rejects invalid term and amount',()=>{assert.throws(()=>premium(-1,.01,12));assert.throws(()=>premium(100,.01,0));});
test('claim transitions prevent double approval and settlement',()=>{assert.equal(canTransition('ASSESSING','APPROVED'),true);assert.equal(canTransition('APPROVED','APPROVED'),false);assert.equal(canTransition('SETTLED','SETTLED'),false);});
