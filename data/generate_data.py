"""Generates the synthetic retail-chain dataset (8 normalized tables) as CSV files. Seed fixed for reproducibility."""
import random, csv, bisect, datetime as dt
random.seed(2026)
D=dt.date
def w(name,hdr,rows):
    with open(f"{name}.csv","w",newline="") as f:
        c=csv.writer(f); c.writerow(hdr); c.writerows(rows)

categories=["Electronics","Fashion","Home & Kitchen","Beauty & Personal Care","Sports & Fitness","Books & Stationery","Grocery & Gourmet","Toys & Games"]
w("categories",["category_id","category_name"],[(i+1,c) for i,c in enumerate(categories)])
price_range={1:(799,59999),2:(299,4999),3:(399,14999),4:(149,2999),5:(299,9999),6:(99,1499),7:(99,1999),8:(199,4999)}
adj=["Pro","Lite","Max","Plus","Classic","Smart","Eco","Prime","Ultra","Essential"]
noun={1:["Earbuds","Speaker","Smartwatch","Power Bank","Webcam","Keyboard","Monitor","Tablet","Router","Headphones"],
2:["T-Shirt","Jeans","Sneakers","Hoodie","Jacket","Kurta","Wallet","Backpack","Sunglasses","Watch"],
3:["Air Fryer","Mixer","Cookware Set","Kettle","Lamp","Bedsheet","Purifier","Vacuum","Cooker","Organizer"],
4:["Face Wash","Serum","Sunscreen","Shampoo","Moisturizer","Trimmer","Perfume","Hair Dryer","Lipstick","Body Lotion"],
5:["Yoga Mat","Dumbbell Set","Cycle","Skipping Rope","Gym Bag","Protein Shaker","Running Shoes","Cricket Bat","Football","Resistance Bands"],
6:["Notebook","Pen Set","Planner","Textbook","Sketch Kit","Desk Organizer","Calculator","Novel","Handbook","Marker Set"],
7:["Coffee Beans","Dry Fruits","Olive Oil","Tea Box","Honey","Protein Bars","Muesli","Spice Kit","Snack Pack","Chocolate Box"],
8:["Board Game","Puzzle","RC Car","Building Blocks","Doll House","Art Set","Soft Toy","Card Game","Science Kit","Action Figure"]}
suppliers=["Apex Traders","BlueLine Supply","Nova Distributors","Sunrise Wholesale","Metro Suppliers","Zenith Imports"]
products=[];pid=1
for cid in range(1,9):
    lo,hi=price_range[cid]
    for k in range(38):
        base=noun[cid][k%10]; name=f"{random.choice(adj)} {base} {k//10+1}"
        price=round(random.uniform(lo,hi)/10)*10 or lo
        margin={1:.22,2:.5,3:.35,4:.55,5:.4,6:.5,7:.3,8:.45}[cid]*random.uniform(.8,1.2)
        products.append((pid,name,cid,price,round(price*(1-margin)),random.choice(suppliers)));pid+=1
w("products",["product_id","product_name","category_id","unit_price","cost_price","supplier"],products)

store_def=[("Hyderabad","Telangana","South"),("Hyderabad","Telangana","South"),("Hyderabad","Telangana","South"),("Bengaluru","Karnataka","South"),("Bengaluru","Karnataka","South"),("Chennai","Tamil Nadu","South"),("Kochi","Kerala","South"),("Mumbai","Maharashtra","West"),("Mumbai","Maharashtra","West"),("Pune","Maharashtra","West"),("Ahmedabad","Gujarat","West"),("Delhi","Delhi","North"),("Delhi","Delhi","North"),("Gurugram","Haryana","North"),("Jaipur","Rajasthan","North"),("Lucknow","Uttar Pradesh","North"),("Kolkata","West Bengal","East"),("Kolkata","West Bengal","East"),("Bhubaneswar","Odisha","East"),("Patna","Bihar","East")]
stores=[(i+1,f"Store {i+1:02d} - {c}",c,s,r,D(2018+i%5,1+i%12,1)) for i,(c,s,r) in enumerate(store_def)]
w("stores",["store_id","store_name","city","state","region","opened_date"],stores)
S=len(stores); store_w=[1.4,1.1,.9,1.3,1.0,1.0,.7,1.4,1.1,.9,.7,1.3,1.0,.8,.7,.6,.9,.7,.5,.5]

first=["Aarav","Vivaan","Aditya","Ishaan","Rohan","Karthik","Arjun","Sai","Ananya","Diya","Priya","Sneha","Kavya","Meera","Neha","Pooja","Riya","Lakshmi","Divya","Anjali","Rahul","Vikram","Manoj","Suresh","Harsha","Nikhil","Tanvi","Isha","Varun","Deepak","Aisha","Imran","Farah","Gurpreet","Simran","Tarun","Mohan","Latha","Ramesh","Swati"]
last=["Sharma","Reddy","Patel","Iyer","Nair","Gupta","Singh","Rao","Kumar","Das","Mehta","Joshi","Verma","Naidu","Menon","Shah","Bose","Chowdhury","Kapoor","Pillai","Khan","Gill","Mishra","Yadav","Banerjee"]
roles=[("Store Manager",65000,95000),("Assistant Manager",42000,60000),("Sales Associate",18000,30000),("Cashier",16000,24000),("Inventory Clerk",17000,26000)]
employees=[];eid=1
for sid in range(1,S+1):
    employees.append((eid,f"{random.choice(first)} {random.choice(last)}",sid,"Store Manager",D(2018,1,1)+dt.timedelta(days=random.randint(0,1400)),random.randint(65,95)*1000));eid+=1
    for role,lo,hi in [roles[1]]+[roles[2]]*4+[roles[3]]*2+[roles[4]]:
        employees.append((eid,f"{random.choice(first)} {random.choice(last)}",sid,role,D(2019,1,1)+dt.timedelta(days=random.randint(0,2400)),random.randint(lo//1000,hi//1000)*1000));eid+=1
w("employees",["employee_id","employee_name","store_id","role","hire_date","monthly_salary"],employees)
emp_by_store={}
for e in employees:
    if e[3] in("Sales Associate","Cashier","Assistant Manager"): emp_by_store.setdefault(e[2],[]).append(e[0])

cities=[("Hyderabad","Telangana"),("Bengaluru","Karnataka"),("Chennai","Tamil Nadu"),("Kochi","Kerala"),("Mumbai","Maharashtra"),("Pune","Maharashtra"),("Ahmedabad","Gujarat"),("Delhi","Delhi"),("Gurugram","Haryana"),("Jaipur","Rajasthan"),("Lucknow","Uttar Pradesh"),("Kolkata","West Bengal"),("Bhubaneswar","Odisha"),("Patna","Bihar")]
cw=[16,14,10,5,14,8,5,13,4,4,3,8,2,2]
NC=5000;customers=[]
for i in range(1,NC+1):
    c,s=random.choices(cities,cw)[0]
    sd=D(2022,6,1)+dt.timedelta(days=int(random.random()**1.2*1300))
    customers.append((i,f"{random.choice(first)} {random.choice(last)}",f"customer{i}@example.com",c,s,sd,random.choices(["Regular","Premium","Corporate"],[72,22,6])[0]))
w("customers",["customer_id","customer_name","email","city","state","signup_date","segment"],customers)
customers.sort(key=lambda c:c[5]); signup=[c[5] for c in customers]

seas={1:.8,2:.75,3:.9,4:.9,5:.95,6:.9,7:1.0,8:1.05,9:1.15,10:1.55,11:1.6,12:1.3}
pay=["UPI","Credit Card","Debit Card","Net Banking","Cash on Delivery","Wallet"];payw=[38,22,16,6,12,6]
cat_pop=[28,24,14,10,8,6,6,4]
prod_by_cat={c:[p for p in products if p[2]==c] for c in range(1,9)}
orders=[];items=[];ships=[];oid=iid=sid_=1
carriers=["BlueDart","Delhivery","DTDC","Ecom Express","India Post"];car_w=[28,32,16,14,10]
car_delay={"BlueDart":.08,"Delhivery":.12,"DTDC":.22,"Ecom Express":.18,"India Post":.38}
d=D(2023,1,1);end=D(2025,12,31)
while d<=end:
    g=1+.5*((d-D(2023,1,1)).days/1095)
    n=max(5,int(random.gauss(36*seas[d.month]*g*(1.2 if d.weekday()>=5 else 1),5)))
    hi=bisect.bisect_right(signup,d)
    for _ in range(n):
        cu=customers[random.randrange(hi)] if hi>0 else customers[0]
        st=random.choices(range(1,S+1),store_w)[0]
        ch=random.choices(["In-Store","Online"],[62,38])[0]
        status=random.choices(["Delivered","Cancelled","Returned"],[91,4,5])[0]
        emp=random.choice(emp_by_store[st])
        orders.append((oid,cu[0],st,emp,d,ch,status,random.choices(pay,payw)[0]))
        for _ in range(random.choices([1,2,3,4,5],[40,30,17,9,4])[0]):
            cat=random.choices(range(1,9),cat_pop)[0]; p=random.choice(prod_by_cat[cat])
            q=random.choices([1,2,3,4],[72,18,7,3])[0]
            disc=random.choices([0,5,10,15,20,25],[50,14,15,11,7,3] if d.month not in(10,11) else [22,12,22,20,16,8])[0]
            items.append((iid,oid,p[0],q,p[3],disc));iid+=1
        if ch=="Online" and status!="Cancelled":
            car=random.choices(carriers,car_w)[0]
            ship=d+dt.timedelta(days=random.randint(0,2)); promised=3 if car!="India Post" else 6
            delay=random.choices([0,1,2,3,5],[1-car_delay[car],car_delay[car]*.45,car_delay[car]*.3,car_delay[car]*.15,car_delay[car]*.10])[0]
            dd=ship+dt.timedelta(days=promised+random.choice([-1,0,0,0])+delay)
            ships.append((sid_,oid,car,ship,dd,promised,"Delivered" if status=="Delivered" else "Returned"));sid_+=1
        oid+=1
    d+=dt.timedelta(days=1)
w("orders",["order_id","customer_id","store_id","employee_id","order_date","channel","order_status","payment_method"],orders)
w("order_items",["order_item_id","order_id","product_id","quantity","unit_price","discount_pct"],items)
w("shipments",["shipment_id","order_id","carrier","ship_date","delivery_date","promised_days","shipment_status"],ships)

inv=[]
for s_ in range(1,S+1):
    for p in products:
        rl=random.choice([10,15,20,25,30])
        inv.append((s_,p[0],max(0,int(random.gauss(rl*2.2,rl*1.1))),rl,D(2025,12,1)+dt.timedelta(days=random.randint(0,30))))
w("inventory",["store_id","product_id","quantity_on_hand","reorder_level","last_restock_date"],inv)
print(dict(customers=NC,products=len(products),stores=S,employees=len(employees),orders=len(orders),order_items=len(items),shipments=len(ships),inventory=len(inv)))
