extends RefCounted
# Central sector of every region from layout version 6. Plans use road
# coordinates [along, across]; negative across is the far side of the street.
# The table fixes the look of a place, the run seed only shifts small details.
const Props=preload("res://old/street_props.gd")
const Monuments=preload("res://old/monuments.gd")
const S=Vector3(.74,.96,.79)
const K=Vector3(.69,.89,.76)
const M=Vector3(.95,1.,.92)
const W=Vector3(1.09,1.,1.)
const L=Vector3(1.23,1.14,1.03)
const H=Vector3(1.33,1.22,1.14)
const GABLE=0
const SHED=2
const SHOP=3
const FLAT=9
const CLINIC=10
const TANKS=20
const QUONSET=40
const BASE=-2
# houses [along, across, sign, room, roof, size, paint, turn]
# lot    [along, across, outpost, sign]
# mark   [along, across, turn]
# yard   [along, across, half length, half depth, colour]
# props  [name, along, across, turn, option]; "?" marks a seeded extra.
const PLANS=[
	{"houses":[[-5.3,-11.7,"HOME 12",0,GABLE,M,"975035",.05],[5.5,-12.1,"HOME 14",1,GABLE,M,"5f7a78",-.07],[-11.4,11.4,"GARAGE",2,GABLE,K,"8a7a45",0.]],
		"lot":[10.4,12.1,2,"NURSERY"],"mark":[-2.4,9.5,.06],"yard":[-2.4,9.6,4.6,2.9,"9d8053"],"horizon":"homes",
		"drums":[[-11.8,-5.5],[1.2,-5.5],[14.2,-5.6]],
		"props":[["picket",-8.3,-6.9],["picket",-2.6,-6.9],["picket",2.7,-6.9],["picket",8.3,-6.9],["mailbox",-3.5,-6.1],["mailbox",7.3,-6.1],["hydrant",-7.4,5.7],
			["car",9.4,2.80,.09,"8f5a3c"],["car",-13.,2.70,.05,"6b7f78",true],["oak",.1,-10.4],["oak",3.6,14.2],["lamp",11.9,-5.4],["lamp",-6.6,5.4],["bench",3.,6.3],["bin?",-1.2,-6.3],["bin?",6.7,5.9],["cart?",1.9,2.4,.6]]},
	{"houses":[[-8.6,-12.2,"BANK",9,TANKS,L,"6b655a",0.],[10.6,-11.5,"SHOPS",4,SHOP,M,"9b4433",0.],[-8.3,11.5,"METRO",8,FLAT,S,"3f6672",0.]],
		"lot":[2.,12.2,0,"DINER"],"mark":[1.7,-8.3,0.],"yard":[1.4,-8.2,4.4,2.9,"87817a"],"horizon":"town","station":true,
		"drums":[[-12.9,-5.6],[6.1,-5.6],[6.6,5.7]],
		"props":[["crosswalk",-3.7,0.],["crosswalk",3.7,0.],["car",7.4,2.90,.13,"d0a03a"],["car",-8.9,3.10,-.22,"d0a03a"],["car",12.7,2.63,.02,"585f66",true],["booth",11.7,8.2],["booth",-14.8,8.4,.3],["planter",9.2,8.4],["planter",14.3,8.4],["bench",12.,10.6],
			["lamp",-4.9,5.4],["lamp",13.2,-5.4],["billboard",-3.6,-15.4,0.,"NO EXIT"],["bin?",-5.6,5.9],["bin?",5.3,-5.9],["papers",0.,2.4],["papers?",-5.,-3.]]},
	{"houses":[[-3.5,-13.2,"EMERGENCY",12,CLINIC,H,"994336",0.],[7.7,-11.4,"PHARMACY",10,SHOP,S,"4f7a6a",0.],[-11.,11.6,"WARD 2",11,CLINIC,M,"7e8f8a",0.]],
		"lot":[8.,12.,0,"CANTEEN"],"mark":[-3.1,9.7,0.],"yard":[-3.1,9.6,3.9,2.7,"8d897c"],"horizon":"pines",
		"drums":[[2.6,-5.6],[-14.6,-5.6],[3.3,5.6]],
		"props":[["fleet",-7.6,2.73,.06,2],["fleet",11.2,2.87,-.12,2],["bed",-6.8,-7.],["bed",-5.6,-8.2,.5],["bed",.6,-7.2,1.2],["bed",4.6,-2.4,.3],["helipad",12.6,-9.4],["lamp",-9.9,-5.4],["lamp",4.4,5.4],["lamp",10.6,-5.4],["planter",-10.7,-9.],["bench",11.8,-6.4],["bags?",-1.2,3.6],["wheelchair?",1.4,5.9],["papers",-3.4,-6.4],["bed?",2.4,2.5,.8]]},
	{"houses":[[-7.4,-11.4,"ARCADE",36,SHOP,S,"7d4f86",0.],[10.4,-11.9,"FOOD HALL",5,SHOP,W,"b07a35",0.],[-6.2,13.6,"ANCHOR",4,SHED,H,"8f5a48",0.]],
		"lot":[6.6,12.1,0,"PIZZA"],"mark":[1.,-9.8,0.],"yard":[1.,-9.8,4.2,3.6,"a08f7b"],"horizon":"town","station":true,
		"drums":[[-10.4,-5.6],[4.2,-5.4],[-.7,5.6]],
		"props":[["car",12.2,4.2,1.42,"7f4337"],["car",9.1,4.2,1.55,"9c9a86",true],["car",-9.4,4.2,1.66,"4f6d6a"],["bays",9.1,3.],["bays",-9.4,3.],["cart",3.7,3.6,.4],["cart",-3.2,-3.2,1.1],["cart",-4.4,5.9,2.],["cart?",5.4,-6.4,.7],["planter",4.6,-13.6],["planter",-2.9,-13.8],["bench",5.3,-7.6,1.57],["lamp",-3.,5.4],["lamp",6.6,-5.4],["sign",13.2,6.4,0.,"MALL"],["bin?",-3.7,-6.3],["papers",7.,-3.]]},
	{"houses":[[-9.7,-11.8,"CLASS A",7,GABLE,W,"8c4a38",0.],[10.6,-11.5,"LABS",35,TANKS,S,"577a78",0.],[-5.2,13.6,"GYM",36,SHED,H,"44617a",0.]],
		"lot":[6.4,12.1,1,"FIRE CO."],"mark":[1.1,-8.4,.06],"yard":[1.2,-8.3,5.2,2.2,"86817a"],"horizon":"pines",
		"drums":[[-14.6,-5.6],[7.2,-5.6],[1.2,5.6]],
		"props":[["court",12.6,8.9],["bench",-4.6,-11.6,1.57],["bench",5.4,-12.2],["planter",7.1,-10.9],["planter",-3.7,-14.2],["bikes",-13.4,6.6],["lamp",-5.4,-5.4],["lamp",8.4,-5.4],["lamp",2.4,5.4],["oak",2.6,-14.8],["car",8.7,2.70,.05,"6d7b52"],["crosswalk",-2.,0.],["papers",1.,-5.4],["papers",-2.3,3.],["bench?",9.9,6.2],["bin?",-8.,5.8],["bag?",4.4,3.1]]},
	{"houses":[[-10.6,-12.5,"CELLS",24,BASE,L,"545c6b",0.],[8.4,-11.5,"WARDEN",9,FLAT,S,"6a6456",0.],[-1.3,12.9,"INTAKE",25,BASE,M,"5d6a5e",0.]],
		"lot":[9.4,12.,3,"LAUNDRY"],"mark":[.2,-9.2,0.],"yard":[.2,-9.4,4.6,2.8,"77736e"],"horizon":"town","fort":true,"perimeter":true,"defenses":true,
		"drums":[[-13.6,5.6],[4.7,-5.6],[2.4,5.6]],
		"props":[["truck",-9.6,3.25],["bags",12.7,-5.8],["bags",-4.7,5.9],["barrier",-3.3,-6.4],["barrier",4.6,-7.8,1.57],["kennel",3.7,-13.6],["bench",-7.,7.6],["barrier?",12.,5.7],["papers?",3.,-2.4]]},
	{"houses":[[-9.,-11.7,"PRESS",17,SHED,W,"5f665c",0.],[-10.2,11.5,"MAGNET",18,TANKS,S,"8a5a35",0.],[-1.2,11.8,"SALVAGE",21,GABLE,M,"75553f",0.]],
		"lot":[8.1,12.1,3,"FOUNDRY"],"mark":[1.4,-8.5,0.],"yard":[2.,-8.5,5.4,2.4,"564c46"],"horizon":"works","station":true,"dust":["6b5344",.16],
		"drums":[[-4.2,-5.6],[12.,-5.6],[4.4,5.6]],
		"props":[["scrap",12.2,-9.4],["scrap",12.6,-13.2,.8],["container",3.2,-13.4,.05,"8c4a33"],["fleet",-7.4,2.87,.12,3],["car",9.,2.97,-.16,"6c7058"],["tyres",-3.4,5.9],["tyres",-5.6,6.4],["tyres",12.6,5.8],["spool",13.6,-6.2],["chimney",-14.8,-14.4],["lamp",8.8,-5.4],["tyres?",9.7,-6.4],["pallets?",-13.8,6.2],["scrap?",13.6,9.]]},
	{"houses":[[-8.6,-11.5,"FUEL",19,SHOP,M,"537473",0.],[-10.8,11.4,"SERVICE",15,SHED,S,"9b5a34",0.],[-2.6,11.7,"MART",3,SHOP,S,"7b8a4d",0.]],
		"lot":[6.6,12.1,1,"FIRE CO."],"mark":[1.6,-9.3,0.],"yard":[1.4,-9.2,5.6,3.4,"767069"],"horizon":"town","station":true,"dust":["4b443f",.1],
		"drums":[[-4.4,-5.6],[7.4,-6.2],[8.6,-6.4],[.7,5.6],[-6.9,5.6]],
		"props":[["pumps",11.4,-8.6],["fleet",10.6,2.70,.05,1],["fleet",-8.8,2.83,-.1,1],["tank",11.6,-13.2],["tank",4.4,-14.6],["tyres",-13.8,6.1],["car",3.2,4.3,1.2,"a34b33"],["lamp",6.4,-5.4],["lamp",11.2,5.4],["sign",13.6,6.8,0.,"LAST GAS"],["bags?",-12.8,-6.2],["bin?",-5.4,5.9],["puddle",11.6,-6.3,0.,"28262b"]]},
	{"houses":[[-8.,-11.5,"CUSTOMS",6,FLAT,S,"49656f",0.],[12.4,-12.,"OFFICE",9,GABLE,S,"7e6a4b",0.],[-7.4,13.7,"CARGO 8",16,SHED,H,"456659",0.]],
		"lot":[5.4,12.1,3,"FOUNDRY"],"mark":[.2,-10.,0.],"yard":[2.4,-10.,5.6,3.2,"6f6e70"],"horizon":"stacks","station":true,
		"drums":[[-11.6,-5.6],[8.6,-5.6],[-1.2,5.6]],
		"props":[["container",12.6,9.8,1.57,"a8512f",2],["container",-8.6,2.9,.08,"3f6a78"],["container",10.8,2.9,-.06,"b1833c"],["container",-3.6,-15.,0.,"7c4a3a"],["bollard",-4.6,-6.],["bollard",-2.6,-6.],["bollard",3.4,-6.],["bollard",5.4,-6.],["pallets",9.4,8.2],["spool",-12.6,-7.9],["lamp",-4.2,5.4],["barrier?",1.4,5.8],["pallets?",-12.4,6.3]]},
	{"houses":[[-8.8,-11.6,"CONTROL",23,TANKS,M,"40606f",0.],[11.4,-11.5,"TRACKS",15,SHED,S,"8a5a3a",0.],[-3.,12.4,"LINE 9",8,FLAT,W,"4f6b52",0.]],
		"lot":[],"mark":[1.2,-8.6,0.],"yard":[1.4,-8.7,4.6,2.2,"6c6862"],"horizon":"town","rails":true,"dust":["5b5148",.12],
		"drums":[[-4.3,-5.6],[7.6,-5.6],[3.,6.6]],
		"props":[["tram",9.8,3.6],["buffer",-17.,3.6],["ties",9.6,9.6],["container",12.4,13.,0.,"6a5a45"],["trolley",-10.6,6.8],["lamp",-5.1,-5.4],["lamp",7.8,6.6],["spool",-12.4,9.2],["ties",5.8,-14.2],["bench",-13.8,-7.2],["ties?",-13.2,12.],["papers?",2.,1.5],["bin?",3.6,-5.9]]},
	{"houses":[[-10.2,-11.4,"PASS",28,SHOP,K,"926438",0.],[10.4,-11.4,"SECURITY",9,FLAT,K,"5b6a77",0.],[-9.8,11.6,"TICKETS",8,GABLE,M,"6f7f5b",0.]],
		"lot":[1.6,12.1,1,"RESCUE"],"mark":[.1,-7.9,0.],"yard":[.1,-7.9,5.2,2.1,"8a8378"],"horizon":"town","station":true,
		"drums":[[-6.6,-5.7],[5.8,-5.7],[-5.2,5.7]],
		"props":[["car",-6.6,2.66,.03,"74503e"],["car",-12.6,2.70,-.05,"8d8b74",true],["car",11.8,2.68,.04,"4e646c"],["fleet",5.6,2.66,-.03,4],["barrier",3.6,-13.4],["barrier",.6,-13.4],["barrier",-2.6,-13.4],["cone",-2.6,.7],["cone",-1.2,.9],["cone",.2,1.2],["cone",1.6,1.6],["booth",8.9,7.3],["barrier",9.4,6.],["barrier",12.4,6.],["lamp",-6.2,5.4],["lamp",6.4,-5.4],["billboard",12.6,13.4,3.14,"TOLL AHEAD"],["bag?",-9.7,-2.6],["cone?",3.,2.],["papers?",8.,-2.8]]},
	{"houses":[[-8.4,-11.5,"INTAKE",22,TANKS,S,"4b6c74",0.],[9.8,-12.2,"TURBINE",18,SHED,L,"5d6a64",0.],[7.,11.7,"VALVE",20,TANKS,M,"8a6a3f",0.]],
		"lot":[],"mark":[.4,-9.4,0.],"yard":[.4,-9.4,3.8,3.2,"5f6664"],"horizon":"pines","turf":["6f7d4c",.45],
		"drums":[[-4.7,-5.6],[4.6,-5.6],[-1.4,5.6]],
		"props":[["pipes",-7.8,8.4],["pipes",-7.8,11.2],["valve",-2.4,8.6],["tank",-8.,14.6],["lamp",-12.4,-5.4],["lamp",3.6,5.4],["car",-10.4,2.78,.08,"5a6f74",true],["bags",11.2,2.8],["barrier",-12.4,6.2],["puddle",3.4,-4.2,0.,"3f5a5e"],["puddle",-3.2,5.8,.6,"3f5a5e"],["spool?",13.6,6.4],["bags?",-1.2,3.4]]},
	{"houses":[[-7.4,-11.6,"RANGER",28,GABLE,S,"975035",0.],[11.2,-11.6,"DISPATCH",27,GABLE,M,"6d6c45",0.],[-1.7,12.1,"GARAGE",16,GABLE,L,"8a5b38",0.]],
		"lot":[10.4,12.2,0,"DINER"],"mark":[1.4,-9.4,0.],"yard":[1.6,-9.3,4.2,2.9,"75603f"],"horizon":"pines","crash":true,"turf":["6e7a43",.3],
		"drums":[[-11.4,-5.6],[7.2,-5.6],[-8.6,5.4]],
		"props":[["fleet",10.2,-2.73,.06,0],["fence",-11.,3.2,.13],["lamp",7.8,5.4],["pine",-3.6,-14.8,0.,4.6],["pine",6.2,-14.6,0.,5.2],["pine",14.9,-15.2,0.,4.2],["pine",-14.2,-13.4,0.,5.],["logs",-11.8,10.6],["pine",-14.6,13.8,0.,3.4],["stump?",-3.8,-7.],["stump?",6.6,-7.2],["logs?",-12.8,-8.6,1.2]]},
	{"houses":[[-9.2,-13.2,"BARN",0,GABLE,H,"96432f",0.],[-7.2,11.6,"GRAIN",17,SHED,M,"a77032",0.],[2.4,11.5,"FEED",3,GABLE,S,"7a7044",0.]],
		"lot":[],"mark":[1.5,-9.7,0.],"yard":[1.6,-9.6,5.2,2.8,"a78c56"],"horizon":"silos","turf":["b89c4e",.75],"dust":["a78c5a",.16],"blades":["cdb35e","b99a43","e2ca83","8f7c38"],
		"drums":[[-3.8,-5.6],[7.4,-5.6],[-2.4,5.6]],
		"props":[["silo",8.4,-11.4],["silo",12.4,-11.4],["crops",11.6,9.6,0.,[4.4,3.4]],["crops",-2.2,-15.4,0.,[4.,1.4]],["bales",9.4,-7.2],["bales",-13.8,8.4,1.3],["bales",7.6,14.4,.4],["tractor",-9.6,2.6],["windpump",14.2,-15.2],["picket",7.6,6.3],["picket",11.4,6.3],["lamp",-12.8,5.4],["bales?",13.6,-6.8,.8],["pallets?",-2.7,9.],["car",10.6,2.83,.1,"7c6a47",true]]},
	{"houses":[[-8.2,-11.5,"BAIT",3,GABLE,S,"6b7a52",.05],[2.2,-12.2,"ROOK HUT",0,GABLE,M,"5c6a5a",-.06],[8.6,11.9,"BOATS",16,SHED,W,"7a5d42",0.]],
		"lot":[],"mark":[-3.1,9.2,.05],"yard":[-3.,9.4,5.,3.1,"4d5236"],"horizon":"snags","turf":["5d6b34",.8],"dust":["5b5338",.36],"blades":["7f8b43","59692f","99a35a","4a5a2c"],
		"drums":[[-11.4,-5.6],[6.4,-5.6],[3.2,5.6]],
		"props":[["reeds",11.6,-9.4,0.,[2.8,2.6]],["puddle",11.6,-9.4,.3,"4f5f3a",2.6],["reeds",-13.4,8.6,0.,[1.4,3.]],["puddle",-12.8,9.,0.,"4f5f3a",2.2],["snag",7.6,-14.8],["snag",-13.9,-12.6],["snag",-10.2,13.6],["snag",14.6,-12.4],["puddle",-1.6,1.8,.4,"4a5637",1.7],["puddle",8.,-2.2,.8,"4a5637",1.5],["boards",-3.,-8.2],["boards",12.4,6.4],["logs",-13.4,-7.4,.3],["reeds?",5.4,-7.6,0.,[.8,.8]],["lamp",-12.8,5.4],["car",-9.6,3.06,.2,"5f6a45",true],["reeds",2.6,14.6,0.,[1.6,1.2]]]},
	{"houses":[[-8.4,-13.3,"CRUSHER",17,SHED,H,"8a7448",0.],[-5.4,11.5,"ASSAY",6,TANKS,S,"7a5f48",0.],[2.6,11.5,"BLASTING",19,FLAT,S,"9a4a30",0.]],
		"lot":[10.4,12.,1,"FIRST AID"],"mark":[2.,-9.2,0.],"yard":[2.6,-9.2,6.2,3.4,"8f8064"],"horizon":"rocks","station":false,"turf":["938467",.82],"dust":["94866a",.34],"blades":["a08f5d","8b7c50","b8a878","6f6845"],
		"drums":[[-12.2,-5.6],[-1.8,-5.6],[6.6,5.6]],
		"props":[["heap",12.6,-12.6,0.,"9b8d72",2.3],["heap",-13.,8.4,0.,"7d7363",1.9],["boulder",11.8,-8.2,0.,1.3],["boulder",14.8,-9.6,.8,1.],["boulder",-10.6,13.8,.3,1.2],["boulder",7.6,-15.2,1.,1.4],["belt",-1.8,-14.9],["fleet",-9.,2.83,.1,3],["boulder",9.6,2.9,.6,.9],["barrier",-13.6,-7.2,1.4],["lamp",-2.2,5.4],["boulder?",-9.6,-6.8,.4,.6],["boulder?",6.2,-6.4,1.1,.6],["boulder?",-1.4,6.4,.2,.55],["spool?",12.6,6.6]]},
	{"houses":[[-7.8,-11.8,"SHELTER",24,GABLE,M,"9b4b34",0.],[3.4,-11.6,"BOILER",18,TANKS,S,"4f6a78",0.],[-12.,11.4,"SONDE",27,FLAT,K,"a07036",0.]],
		"lot":[8.,12.1,1,"HEATING"],"mark":[-2.8,9.7,0.],"yard":[-2.8,9.8,5.4,3.2,"b4bcc0"],"horizon":"snow","turf":["c5ced2",.9],"dust":["c9d1d6",.62],"coat":"snow","blades":["a9a98c","c8cbbd","dfe4e2","8a8d74"],"station":false,
		"drums":[[-3.,-5.6],[7.4,-5.6],[2.7,5.6]],
		"props":[["drift",10.4,-9.6,0.,3.],["drift",-13.4,-8.,.4,2.],["drift",-1.6,-14.6,0.,2.4],["drift",13.,6.2,.2,1.8],["drift",-7.6,6.6,.1,1.4],["flag",-13.2,-4.9],["flag",-6.6,4.9],["flag",0.,-4.9],["flag",6.6,4.9],["flag",13.2,-4.9],["snowmobile",10.6,-6.7,.4],["crates",10.8,-12.8],["crates",13.4,8.4,.5],["pine",13.2,-14.6,0.,4.4],["pine",-3.,-16.,0.,3.8],["car",9.8,2.83,.1,"6f7f86",true],["lamp",-5.6,5.4],["drift?",6.6,2.7,.6,1.1],["crates?",-12.6,-11.2]]},
	{"houses":[[-8.4,-11.8,"LODGE",0,GABLE,W,"4a3a30",0.],[-9.4,11.5,"STORE",3,SHOP,S,"54423a",0.],[2.,11.7,"CHAPEL",7,GABLE,M,"5b4b43",0.]],
		"lot":[],"mark":[1.2,-9.8,0.],"yard":[1.,-9.7,3.9,3.4,"3b3431"],"horizon":"dead","turf":["54493f",.85],"dust":["4c4440",.34],"coat":"ash","blades":["4b4138","6a5a45","332d2a","87714c"],
		"drums":[[-3.4,-5.6],[6.6,-5.6],[-5.4,5.6]],
		"props":[["snag",7.4,-9.2,0.,true],["snag",11.4,-13.2,0.,true],["snag",13.8,-7.8,0.,true],["snag",9.8,9.2,0.,true],["snag",13.6,13.,0.,true],["snag",-3.6,13.8,0.,true],["snag",-14.4,-13.8,0.,true],["ruin",11.2,9.8],["car",9.2,3.36,.34,"3c3533"],["car",-8.8,3.47,-.4,"3f3936",true],["fleet",4.,2.87,.12,0],["ruin?",12.8,-10.6,1.57],["logs",-13.8,8.2,.4],["embers",-1.6,2.9],["embers",7.4,-6.6],["embers?",10.4,6.4],["embers?",-5.,-6.7],["lamp",-12.8,-5.4]]},
	{"houses":[[-8.6,-11.5,"RELAY",27,FLAT,S,"695853",0.],[11.4,-11.7,"RADIO",28,FLAT,M,"506a5e",0.],[-7.2,11.8,"POWER",23,TANKS,W,"7a6038",0.]],
		"lot":[5.8,12.1,0,"MESS"],"mark":[-.6,-9.9,0.],"yard":[-.2,-9.8,4.7,3.1,"72706a"],"horizon":"pines","station":true,
		"drums":[[-12.,-5.6],[4.6,-5.6],[-2.8,5.6]],
		"props":[["mast",5.5,-12.4],["mast",13.4,13.6,0.,7.],["dish",12.8,8.6,.4],["cable",5.5,-9.4],["genset",-13.8,8.],["genset",-13.8,11.4],["spool",3.2,-6.3],["barrier",-4.7,-6.6],["fence",9.,5.9],["fence",13.,5.9],["fleet",-8.8,2.68,.04,4],["car",9.8,2.75,-.07,"59603f",true],["lamp",-5.,-5.4],["cable?",-12.6,-7.4],["spool?",-1.,6.6]]},
	{"houses":[[-7.2,-12.2,"BARRACKS",24,BASE,L,"5a6048",0.],[4.6,-11.6,"ARMORY",25,BASE,M,"6b6448",0.],[-11.8,11.6,"HQ",26,FLAT,S,"545c6b",0.]],
		"lot":[7.4,12.1,1,"FIRE CO."],"mark":[-3.,9.6,0.],"yard":[-3.,9.6,5.,3.3,"84704d"],"horizon":"pines","turf":["8d8250",.5],"dust":["8c7a57",.24],
		"drums":[[-11.7,-5.6],[-1.2,-5.6],[2.7,5.6]],
		"props":[["hesco",10.8,-7.6,0.,4],["hesco",13.6,-10.6,1.57,4],["tent",11.,-11.6],["flagpole",0.,-14.6],["trap",-13.,2.2],["trap",-11.2,3.1],["trap",-14.4,3.3],["bags",13.2,2.6],["bags",-15.4,-6.2],["hesco",13.6,8.6,1.57,3],["crates",12.4,12.2],["lamp",8.8,-5.4],["trap?",11.4,3.6],["crates?",-14.8,7.4],["bags?",-1.1,5.8]]},
	{"houses":[[-8.6,-11.5,"OMEGA",38,TANKS,S,"4d5a66",0.],[9.6,-11.8,"CRYO",37,TANKS,M,"4f7680",0.],[-7.2,11.8,"ARCHIVE",35,FLAT,W,"4a4d52",0.]],
		"lot":[5.4,12.1,2,"BOTANY"],"mark":[1.1,-9.6,0.],"yard":[1.1,-9.4,4.2,3.4,"4c5256"],"horizon":"dead","fort":true,"dust":["3d3f43",.16],"turf":["5e5f4a",.5],
		"drums":[[-12.2,-5.6],[5.4,-5.6],[-2.2,5.6]],
		"props":[["container",12.6,10.6,1.57,"2f3438"],["container",-3.4,-15.2,0.,"2f3438"],["flood",-4.2,-6.6],["flood",12.9,6.4],["hazmat",11.4,-6.9],["barrier",-13.8,-7.4,1.5],["barrier",14.4,-7.8,1.6],["cryo",5.6,-12.2],["cryo",14.6,-12.6],["fence",-13.4,6.],["fleet",-9.8,2.58,0.,4],["bed",-3.,6.8,.4],["barrier?",9.8,6.1],["hazmat?",-13.4,9.4],["papers?",-5.4,-2.6]]},
	{"houses":[[-10.4,-11.5,"LAB 1",34,CLINIC,S,"3f7d74",0.],[7.8,-11.8,"ISOLATION",37,CLINIC,M,"b08a34",0.],[-3.6,11.8,"CULTURE",34,TANKS,M,"5f7f4c",0.]],
		"lot":[8.8,12.1,2,"GROWLAB"],"mark":[-1.7,-9.3,0.],"yard":[-1.6,-9.2,5.2,2.6,"78837d"],"horizon":"pines","station":true,"turf":["737a43",.35],
		"drums":[[-13.8,-5.6],[3.9,-5.6],[2.4,5.6]],
		"props":[["hazmat",12.8,-8.4],["hazmat",14.,-10.8],["hazmat",-10.6,7.4],["tent",-11.6,11.4,0.,"c3ae86"],["barrier",5.,5.9],["barrier",-7.3,-6.7],["fleet",10.2,2.78,.08,2],["fence",-8.2,3.2,.2],["cryo",3.2,-13.8],["cone",-4.2,1.],["cone",-3.,2.],["cone",2.9,2.2],["lamp",-6.6,-5.4],["lamp",3.6,5.4],["puddle",-10.8,8.8,0.,"7f9a3a",1.2],["bed",12.4,6.2,.3],["cone?",4.4,-2.7],["hazmat?",-14.4,-9.2],["bed?",-7.,6.4,.9]]},
	{"houses":[[-9.,-11.6,"CONTROL",38,TANKS,W,"5a6b74",0.],[9.8,-11.5,"PUMPS",22,TANKS,S,"976036",0.],[-6.,13.5,"TURBINE",18,SHED,H,"66706c",0.]],
		"lot":[],"mark":[1.1,-9.7,0.],"yard":[1.1,-9.6,4.1,3.7,"6b6f6b"],"horizon":"cooling","station":true,"turf":["767444",.4],
		"drums":[[-13.8,-5.6],[6.1,-5.6],[1.2,5.6]],
		"props":[["cooler",7.8,12.9],["coils",13.6,8.4],["coils",13.6,11.8],["coils",14.4,-9.4],["pipes",6.4,8.4],["barrier",-3.9,-6.8],["fence",12.2,5.8],["flood",-13.8,6.6],["lamp",4.6,5.4],["puddle",3.1,5.9,0.,"5aa09a",1.],["fleet",-9.4,2.73,-.06,0],["car",11.4,2.70,.05,"74705e"],["hazmat",5.6,-14.4],["hazmat?",-14.4,-8.2],["cone?",-2.2,.9],["cone?",3.8,1.1]]},
	{"houses":[[-5.2,-13.4,"ASSEMBLY",17,SHED,H,"68706b",0.],[6.6,-11.7,"AVIONICS",39,TANKS,M,"496a78",0.],[-12.,11.5,"TEST BAY",36,SHOP,S,"a0672f",0.]],
		"lot":[7.,12.1,0,"CANTEEN"],"mark":[-3.4,9.1,0.],"yard":[-3.4,9.2,4.,2.7,"6d716f"],"horizon":"works","station":true,
		"drums":[[-10.8,-5.6],[1.6,-5.6],[1.6,5.6]],
		"props":[["pads",12.8,-9.],["pads",12.8,-13.],["pallets",-12.6,-9.],["pallets",-13.2,-12.,.4],["container",13.4,9.6,1.57,"4c6468"],["belt",11.4,-15.8],["fleet",-9.6,2.63,.02,3],["container",9.6,2.8,.03,"9a8f74"],["bollard",.4,6.],["bollard",-7.4,6.],["flood",10.4,-6.6],["lamp",3.2,5.4],["crates?",2.3,-7.],["pallets?",-8.2,-6.4],["cone?",3.,2.]]},
	{"houses":[[-4.8,-11.8,"STORE 1",33,QUONSET,M,"6a6d52",0.],[-11.2,11.7,"STORE 2",33,QUONSET,M,"6a6d52",0.],[-1.2,12.3,"STORE 3",25,QUONSET,L,"74704f",0.]],
		"lot":[8.6,12.,3,"FOUNDRY"],"mark":[4.9,-8.9,0.],"yard":[4.9,-9.,4.9,2.6,"736c5a"],"horizon":"pines","fort":true,"perimeter":true,
		"drums":[[-13.8,-5.6],[10.4,-5.6],[-6.4,5.6]],
		"props":[["berm",0.,-19.],["crates",-11.4,-9.],["crates",4.6,-13.4,.2],["shells",12.,-8.6],["shells",12.,-10.8],["shells",12.,-13.],["hesco",15.,-10.8,1.57,5],["truck",-9.,2.92],["bags",13.8,-5.9],["flood",-13.6,6.6],["crates",13.9,9.6],["bags?",-5.6,3.6],["crates?",12.9,6.6],["pallets?",-10.4,-6.8]]},
	{"houses":[[-9.,-11.4,"GUARD",25,FLAT,K,"5d6a5e",0.],[11.,-11.6,"GENSET",23,TANKS,S,"8a5f35",0.],[-7.4,11.8,"STORES",33,QUONSET,M,"6a6d52",0.]],
		"lot":[],"mark":[1.1,-10.4,0.],"yard":[1.1,-7.6,4.4,2.1,"7a7770"],"horizon":"pines","station":true,"turf":["67703f",.4],
		"drums":[[-13.2,-5.6],[7.4,-5.6],[-3.4,5.6]],
		"props":[["vents",3.6,9.6],["vents",9.8,12.6],["hatch",8.,8.],["berm",4.,15.6],["bollard",-2.8,-5.7],["bollard",-.8,-5.7],["bollard",1.2,-5.7],["bollard",3.2,-5.7],["hesco",-13.4,8.4,1.57,4],["trap",8.8,2.3],["trap",10.8,3.1],["fleet",-9.6,2.70,.05,4],["bags",13.4,6.],["flood",6.4,-6.6],["mast",14.4,-15.2,0.,6.],["trap?",12.6,2.4],["crates?",13.8,10.4],["barrier?",-3.6,6.4]]},
	{"houses":[[-9.6,-11.5,"SCREENING",10,CLINIC,S,"5e8078",0.],[2.6,-12.3,"HOLDING",13,FLAT,L,"7b6a4b",0.],[11.6,11.5,"BURN PIT",19,TANKS,S,"8a4632",0.]],
		"lot":[4.2,12.1,2,"SCHOOL"],"mark":[-5.2,8.9,0.],"yard":[-5.,8.9,5.2,2.8,"7f7a70"],"horizon":"homes","station":true,"turf":["7a7442",.4],
		"drums":[[-13.2,-5.6],[-3.4,-5.6],[8.4,5.6]],
		"props":[["tent",11.6,-9.2,0.,"bda880"],["tent",11.6,-13.,0.,"bda880"],["barrier",-4.4,3.4,1.2],["barrier",-6.2,3.1,1.4],["barrier",7.6,3.2,1.7],["barrier",9.2,3.6,1.4],["bodies",-13.2,9.2],["bodies",7.8,-7.3],["fence",-4.8,-7.4],["fence",9.,-6.],["fleet",12.6,2.73,.06,2],["fence",-12.8,6.2],["lamp",-6.6,-5.4],["chimney",14.2,15.],["hazmat",-14.4,-8.4],["bodies?",12.9,6.4],["cone?",-1.8,.9],["papers",0.,-2.6]]},
	{"houses":[[9.4,-11.8,"CONTROL",28,FLAT,M,"56604a",0.],[-11.4,11.5,"FUELING",19,TANKS,S,"8a5a35",0.],[-3.2,11.6,"TELEMETRY",27,FLAT,S,"4e646c",0.]],
		"lot":[7.6,12.1,1,"CREW"],"mark":[-1.4,-10.2,0.],"yard":[-1.6,-10.2,6.4,3.2,"6e695f"],"horizon":"pines","fort":true,"perimeter":true,
		"drums":[[-9.6,-5.6],[5.2,-5.6],[.8,5.6]],
		"props":[["silohatch",-12.6,-11.6],["cable",-6.8,-6.4],["berm",-1.,-19.2],["fleet",-9.4,2.66,.03,1],["hesco",13.8,-7.,0.,3],["trap",-14.6,2.6],["flood",4.4,-6.8],["flood",-14.4,6.6],["dish",3.4,8.4,-.4],["spool",-7.4,6.9],["genset",14.2,-14.9],["barrier",-7.4,-5.9],["bags?",13.,2.7],["trap?",11.,3.4],["cable?",1.6,6.4]]},
	{"houses":[[-9.8,-11.7,"QUAY 4",13,SHED,M,"6d5148",0.],[9.6,-11.5,"SHELTER",24,GABLE,S,"5f5a4a",0.],[-3.6,11.8,"FERRY",8,GABLE,W,"5a4f55",0.]],
		"lot":[7.6,12.1,2,"NURSERY"],"mark":[.1,-9.4,0.],"yard":[.1,-9.5,5.,3.7,"5b3438"],"horizon":"hive","turf":["6a463f",.8],"dust":["5c3538",.36],"coat":"hive","blades":["8a4c4a","5f2f38","b8a07c","4b2a30"],"station":false,
		"drums":[[-13.8,-5.6],[5.4,-5.6],[2.6,5.6]],
		"props":[["pods",-4.6,-6.6],["pods",13.4,-8.8,.7],["pods",-11.4,9.4,.3],["pods",13.6,8.2,1.1],["roots",-6.,-2.4,.3],["roots",6.4,-3.2,-.4],["roots",-2.6,4.8,2.9],["roots",11.,4.8,2.6],["ribs",-13.4,3.],["ribs",12.8,3.1],["container",9.4,3.35,.2,"5b4a40"],["cocoon",5.6,-7.8],["cocoon",2.8,7.8],["cocoon",-14.4,-8.6],["cocoon?",-8.4,6.6],["pods?",4.8,-14.6],["roots?",1.,-5.4,.1]]},
	{"houses":[[-8.6,-13.2,"HANGAR",32,BASE,Vector3(1.72,1.32,1.48),"6f7774",0.],[12.4,-11.8,"RESCUE",12,GABLE,Vector3(.74,1.,.76),"ac4529",0.],[-.45,13.9,"TOWER",27,BASE,Vector3(.81,1.,.87),"7a6a50",0.]],
		"lot":[10.4,12.2,1,"FIRE CO."],"mark":[4.2,-9.5,0.],"yard":[4.2,-9.4,5.,2.6,"77726a"],"horizon":"pines","runway":true,
		"drums":[[-13.6,5.6],[-10.4,5.5],[8.8,-5.8]],
		"props":[["bags",-5.4,5.9],["flood",-1.6,-6.6],["crates",7.4,-14.2],["crates",3.4,-14.4,.3],["cart?",5.6,5.9],["crates?",5.4,7.4],["pallets",14.4,-6.6,.3]]}]

var plan={}
var id=0
var coat=""
var rng=RandomNumberGenerator.new()
var hard=preload("res://old/geometry.gd").new()

func prepare(arena,mat):
	id=arena.region
	plan=preload("res://old/sector_wild.gd").plan(id,PLANS)
	coat=plan.get("coat","")
	rng.seed=arena.layout_seed*97+id*7+6
	arena.station=plan.get("station",false)
	mat.set_shader_parameter("station",arena.station)
	mat.set_shader_parameter("fort",plan.get("fort",false))
	mat.set_shader_parameter("runway",plan.get("runway",false))
	for key in ["turf","dust"]:
		if not plan.has(key):continue
		var c=Color(plan[key][0])
		mat.set_shader_parameter(key,Vector4(c.r,c.g,c.b,plan[key][1]))
	var y=plan.yard
	var tint=Color(y[4])
	mat.set_shader_parameter("yard",Vector4(y[0],y[1],y[2],y[3]))
	mat.set_shader_parameter("yard_tint",Vector3(tint.r,tint.g,tint.b))
	if plan.has("blades"):arena.blades=plan.blades

func build(d,arena):
	var road=-d.FORWARD.angle()
	for i in 3:
		var h=plan.houses[i]
		var side=1 if h[1]>0 else -1
		d.look={"room":h[3],"roof":h[4]}
		d.structure(arena,d.street(h[0],h[1]),i,h[2],h[6],road+(PI if side>0 else 0.)+h[7],h[5])
	d.look={}
	if plan.lot:
		d.lot=plan.lot[2]
		d.lot_sign=plan.lot[3]
		d.lot_spot=d.street(plan.lot[0],plan.lot[1])
		d.cache=d.street(plan.lot[0],plan.lot[1]-.21)
	var m=plan.mark
	Monuments.place(arena,id,d.street(m[0],m[1]),road+m[2])
	if arena.night:glow(arena)
	if plan.get("defenses",false):d.Base.defenses(arena,-7.3)
	if plan.get("runway",false):
		d.Base.runway(arena)
		Props.helipad(arena,arena.stock,Vector2.ZERO,road)
	if plan.get("crash",false):arena.walls.append([Vector2(-3.4,-1.9),1.19,Vector2(1.06,2.34)])
	if plan.get("rails",false):Props.rails(arena,road)
	for spot in plan.drums:arena.drum(d.street(spot[0]+rng.randf_range(-.2,.2),spot[1]))
	for row in plan.props:
		var extra=row[0].ends_with("?")
		# Always draw the same random values, so one extra never moves another.
		var keep=rng.randf()<.62
		var nudge=Vector2(rng.randf_range(-.22,.22),rng.randf_range(-.12,.12))
		var twist=rng.randf_range(-.05,.05)
		if extra and not keep:continue
		var turn=row[3] if row.size()>3 else 0.
		var kind=row[0].trim_suffix("?")
		var rigid=kind in Props.RIGID
		# Parked vehicles drift to the kerb, never into the supply lane.
		if kind in ["car","fleet","container","tractor"]:
			nudge.y=absf(nudge.y)*signf(row[2])
			twist*=.4
		var p=d.street(row[1]+(0. if rigid else nudge.x),row[2]+(0. if rigid else nudge.y))
		Props.place(arena,hard,kind,p,road+turn+(0. if rigid else twist),row.slice(4))
	if hard.filled():hard.build(arena,preload("res://old/geometry.gd").Paint.MACHINE)
	hard=null
	Props.horizon(arena,plan.horizon,rng)

# A single unshadowed lamp keeps the landmark readable at night.
func glow(arena):
	var mark=arena.get_meta("landmark")
	var lamp=OmniLight3D.new()
	mark.root.add_child(lamp)
	lamp.position=Vector3(0,mark.height*.55+1.2,2.6)
	lamp.omni_range=7.5
	lamp.light_energy=3. if id==17 else 1.7
	lamp.light_color=Color({20:"8fe0dd",22:"8fe6d9",21:"d9e6a0",28:"d8925f",16:"cfe0ff",14:"cfd98a",17:"ff9b57",30:"ffb060",31:"a9d4e0",32:"ffc070"}.get(id,"ffd59a"))
