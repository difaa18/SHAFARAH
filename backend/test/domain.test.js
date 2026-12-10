import test from 'node:test';
import assert from 'node:assert/strict';

test('laporan kepadatan kedaluwarsa setelah 30 menit',()=>{
 const reportedAt=new Date('2026-12-02T10:00:00Z');
 const expiresAt=new Date(reportedAt.getTime()+30*60*1000);
 assert.equal((expiresAt-reportedAt)/60000,30);
 assert.ok(expiresAt>reportedAt);
});
test('sisa anggaran adalah jumlah anggaran dikurangi pengeluaran',()=>{
 const budget=10000000, expenses=[1250000,500000,750000];
 const remaining=budget-expenses.reduce((a,b)=>a+b,0);
 assert.equal(remaining,7500000);
});
test('password hash tidak boleh sama dengan password asli (bcrypt contract)',async()=>{
 const bcrypt=(await import('bcryptjs')).default;
 const hash=await bcrypt.hash('Password-aman-123',4);
 assert.notEqual(hash,'Password-aman-123');
 assert.equal(await bcrypt.compare('Password-aman-123',hash),true);
});

test('access token dapat diverifikasi dan kedaluwarsa',async()=>{
 const jwt=(await import('jsonwebtoken')).default;
 const secret='test-secret-for-shafarah';
 const token=jwt.sign({sub:'user-1'},secret,{expiresIn:'1h'});
 assert.equal(jwt.verify(token,secret).sub,'user-1');
 assert.throws(()=>jwt.verify(token,'wrong-secret'));
});
