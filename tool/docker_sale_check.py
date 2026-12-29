import os,sys,django,json,logging,traceback,uuid
os.environ.setdefault('DJANGO_SETTINGS_MODULE','pernitapi.settings')
django.setup()
logging.disable(logging.CRITICAL)
from django.db import transaction
from django.test import override_settings
from django.contrib.auth import get_user_model
from rest_framework.test import APIClient
from erpsystem.models import *
from erpsystem.services.workflow import FormulaWorkflowService as F
from decimal import Decimal
from django.conf import settings
def send(data):
 print('@@'+json.dumps(data,default=str),flush=True)
def stock():
 i=InventoryProduct.objects.get(warehouse_id=2,product_id=1)
 return [str(i.on_hand_quantity_kg),str(i.quality_hold_quantity_kg),str(i.sellable_quantity_kg)]+[str(InventoryRawMaterial.objects.get(warehouse_id=1,raw_material_id=x).quantity) for x in (7,8)]
try:
 with override_settings(ALLOWED_HOSTS=['testserver','localhost'],CACHES={'default':{'BACKEND':'django.core.cache.backends.locmem.LocMemCache'}}), transaction.atomic():
  u=get_user_model().objects.filter(is_superuser=True,is_active=True).first()
  c=APIClient()
  c.force_authenticate(u)
  f=F.create_draft(1,'DEMO-API','Soy 45% + Soy 46%',Decimal(1000),[dict(raw_material_id=7,quantity_kg='533'),dict(raw_material_id=8,quantity_kg='667')],u)
  F.approve(f.pk,u)
  from erpsystem.models.production import PackingSilo
  bin_id=PackingSilo.objects.create(code='TEST-FG',name='صومعة اختبار',capacity_kg=10000,warehouse_id=2).pk
  line_id=ProductionLine.objects.create(line_name='QA SALE TEMP').pk
  s={m:ProductionSilo.objects.create(code='QA-'+str(m),name='Test '+str(m),production_line_id=line_id,production_wip_warehouse_id=3,created_by=u,input_unit='kg').pk for m in [7,8]}
  spec=ProductPackageSpec.objects.create(product_id=1,name='TEST 25 kg',package_weight_kg=25,is_active=True)
  customer=Customer.objects.create(name='عميل اختبار المبيعات')
  first=JournalEntry.objects.order_by('-pk').first().pk
  send(dict(bin=bin_id,line=line_id,spec=spec.pk,customer=customer.pk,formula=f.pk,silos=s,before=stock()))
  for line in sys.stdin:
   req=json.loads(line)
   if req=='end': break
   if req=='audit':
    entries=[]
    for j in JournalEntry.objects.filter(pk__gt=first).order_by('pk'):
     rows=list(j.lines.values_list('account','amount'))
     assert sum(v for k,v in rows)==0
     entries.append([j.pk,j.event,j.source_id,rows])
    item=InventoryProduct.objects.get(warehouse_id=2,product_id=1)
    b=FinishedGoodsBatch.objects.get(package_spec=spec)
    inv=SalesInvoice.objects.get(customer=customer)
    send(dict(journal=entries,qty=stock(),reserved=item.reserved_quantity_kg,cost=b.material_cost,released=b.cost_released_bags,batch=b.pk,available=b.available_bags,invoice=inv.pk,amount=inv.net_amount,status=inv.status,costStatus=inv.inventory_cost_status))
    continue
   if req=='stock':
    send(stock())
    continue
   path,method,data,form=req
   kw=dict(secure=True,HTTP_IDEMPOTENCY_KEY=str(uuid.uuid4()))
   response=c.get(path,secure=True) if method=='GET' else c.post(path,data,format='multipart' if form else 'json',**kw)
   send([response.status_code,json.loads(response.content or b'{}')])
  transaction.set_rollback(True)
 send(stock())
except Exception:
 send({'exception':traceback.format_exc()})
