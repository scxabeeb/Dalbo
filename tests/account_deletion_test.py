"""Run only against a disposable demo-seeded database."""
import json,os,secrets,unittest,urllib.request,urllib.error
BASE=os.environ.get('LOCALPRO_URL','http://127.0.0.1:5080');PASSWORD=os.environ.get('LOCALPRO_PASSWORD')
def api(path,body=None,token=None):
 request=urllib.request.Request(BASE+'/api'+path,data=json.dumps(body).encode() if body is not None else None,headers={'Content-Type':'application/json',**({'Authorization':'Bearer '+token} if token else {})})
 try:
  with urllib.request.urlopen(request,timeout=30) as response:return response.status,json.loads(response.read() or 'null')
 except urllib.error.HTTPError as error:return error.code,json.loads(error.read() or 'null')
class AccountDeletionTests(unittest.TestCase):
 def test_deletion_revokes_access_and_preserves_unrelated_accounts(self):
  if not PASSWORD:self.skipTest('Disposable database required')
  email='deletion-'+secrets.token_hex(6)+'@example.test'
  self.assertEqual(api('/register',dict(name='Deletion Test',email=email,password=PASSWORD,confirmPassword=PASSWORD,terms=True))[0],200)
  code,tokens=api('/auth/login?useCookies=false',dict(email=email,password=PASSWORD));self.assertEqual(code,200);token=tokens['accessToken']
  self.assertEqual(api('/account/delete',dict(confirmation='DELETE',password=PASSWORD))[0],401)
  self.assertEqual(api('/account/delete',dict(confirmation='no',password=PASSWORD),token)[0],400)
  self.assertEqual(api('/account/delete',dict(confirmation='DELETE',password='wrong'),token)[0],400)
  category=api('/categories')[1][0]['id'];self.assertEqual(api('/service-requests',dict(categoryId=category,description='Private description',address='Private address',city='Somalia',when='Now',paymentPreference='Cash'),token)[0],200)
  self.assertEqual(api('/account/delete',dict(confirmation='DELETE',password=PASSWORD),token)[0],200)
  self.assertEqual(api('/me',token=token)[0],401)
  self.assertNotEqual(api('/auth/refresh',dict(refreshToken=tokens['refreshToken']))[0],200)
  self.assertNotEqual(api('/auth/login?useCookies=false',dict(email=email,password=PASSWORD))[0],200)
  code,admin=api('/auth/login?useCookies=false',dict(email='admin@localpro.test',password=PASSWORD));self.assertEqual(code,200)
  self.assertEqual(api('/account/delete',dict(confirmation='DELETE',password=PASSWORD),admin['accessToken'])[0],400)
if __name__=='__main__':unittest.main(verbosity=2)
