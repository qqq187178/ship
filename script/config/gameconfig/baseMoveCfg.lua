baseMoveCfg={
    --传送特效：id=id；name=名称；pic=图片；icon=图标；useAttExist=限时是否有使用属性；days=道具天数；itemId=道具id；attUp1=使用属性；a1=参数1；a2=参数2；a3=参数3；a4=参数4；a5=参数5；a6=参数6；a7=参数7；a8=参数8；attUp2=拥有属性；maxhp=血量；dmg=攻击；accuracy=命中；evade=机动；crit=暴击；anticrit=装甲；arp=击破；armor=防护；critDmg=暴伤；decritDmg=韧性；spAttUp2=特殊拥有属性；first=先手值；add=带兵量；colloctSpeed=采集速度；moveSpeed=行军速度；capacityBonus=载重量；buildSpeed=建筑速度；studySpeed=科研速度；madeSpeed=生产速度；timeUnit=返还单位时间；resourceBack=返还资源；permanentBack=永久道具返还；strength=强度；isShow=是否在前端显示；areaShow=各平台可见情况（0表示所有平台可见；1表示国内+港台可见；2表示除国内/港台外，其他平台可见）；permanentProp=永久皮肤对应id；et=熵；
    -----使用属性读attUp表
    main={
        {id=1,name="base_move_name_1",pic="icon_base_move_1.png",icon="icon_base_move_1.png",useAttExist=1,days={0,3,30},itemId={"p8364","p8365","p8366"},attUp1={a1=0.002,a2=0.002},attUp2={maxhp=0.01,anticrit=0.01},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=90,isShow=1,areaShow=0,permanentProp="p8364",et=2},
        {id=2,name="base_move_name_2",pic="icon_base_move_2.png",icon="icon_base_move_2.png",useAttExist=1,days={0,3,30},itemId={"p8367","p8368","p8369"},attUp1={a3=0.002,a4=0.002},attUp2={dmg=0.05,arp=5},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=550,isShow=1,areaShow=0,permanentProp="p8367",et=2},
        {id=3,name="base_move_name_3",pic="icon_base_move_3.png",icon="icon_base_move_3.png",useAttExist=1,days={0,3,30},itemId={"p8536","p8537","p8538"},attUp1={a5=0.002,a6=0.002},attUp2={crit=0.05,decritDmg=0.05},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=800,isShow=1,areaShow=0,permanentProp="p8536",et=2},
        {id=4,name="base_move_name_4",pic="icon_base_move_4.png",icon="icon_base_move_4.png",useAttExist=1,days={0,3,30},itemId={"p8637","p8638","p8639"},attUp1={a7=0.002,a8=0.002},attUp2={evade=0.05,critDmg=0.05},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=900,isShow=1,areaShow=0,permanentProp="p8637",et=2},
        {id=5,name="base_move_name_5",pic="icon_base_move_5.png",icon="icon_base_move_5.png",useAttExist=1,days={0,3,30},itemId={"p8678","p8679","p8680"},attUp1={a1=0.002,a3=0.002},attUp2={dmg=0.05,accuracy=0.05},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=550,isShow=1,areaShow=0,permanentProp="p8678",et=2},
        {id=6,name="base_move_name_6",pic="icon_base_move_6.png",icon="icon_base_move_6.png",useAttExist=1,days={0,3,30},itemId={"p8705","p8706","p8707"},attUp1={a2=0.002,a4=0.002},attUp2={crit=0.05,armor=5},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=700,isShow=1,areaShow=0,permanentProp="p8705",et=2},
        {id=7,name="base_move_name_7",pic="icon_base_move_7.png",icon="icon_base_move_7.png",useAttExist=1,days={0,3,30},itemId={"p8745","p8746","p8747"},attUp1={a3=0.002,a5=0.002},attUp2={anticrit=0.05,critDmg=0.05},timeUnit=86400,resourceBack={p={{p19=1,index=1}}},permanentBack={u={{gems=100,index=1}}},strength=800,isShow=1,areaShow=0,permanentProp="p8745",et=2},
    },
    --使用属性：shipType=针对目标类型；sType=海神雕像技能类型；attr=减少对面的属性类型；
    -----shipType 0全体 1战列舰 2潜艇 4护卫舰 8航母 
    -----计算公式 属性值=原属性值*(1-attr.value)   结果向上取整 (击破防护也可按照此逻辑处理)
    -----当 shipType 为 0 1 2 4 8时，attr是常见的10维 后续有可能针对机甲或其他系统特殊处理
    attUp={
        a1={shipType=1,sType=3,attr="dmg"},
        a2={shipType=1,sType=7,attr="maxhp"},
        a3={shipType=8,sType=3,attr="dmg"},
        a4={shipType=8,sType=7,attr="maxhp"},
        a5={shipType=2,sType=3,attr="dmg"},
        a6={shipType=2,sType=7,attr="maxhp"},
        a7={shipType=4,sType=3,attr="dmg"},
        a8={shipType=4,sType=7,attr="maxhp"},
    },
}
