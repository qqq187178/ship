local crazyboss={
    --每日挑战次数
    challenge=10,
    
    --伤害奖励
    -- value : 伤害值
    -- re : 奖励
    dmgreward={
        {value=20000,re={p={{p1=10000,index=1}}},serverreward={props_p1=10000}},   --
        {value=40000,re={p={{p1=50,index=1}}},serverreward={props_p1=50}},   --
        {value=80000,re={p={{p1=20,index=1}}},serverreward={props_p1=20}},   --
        {value=160000,re={p={{p10=1,index=1}}},serverreward={props_p10=1}},   --
        {value=320000,re={p={{p6=20,index=1}}},serverreward={props_p6=20}},   --
        {value=640000,re={p={{p11=100,index=1}}},serverreward={props_p11=100}},   --
        {value=1280000,re={p={{p12=300,index=1}}},serverreward={props_p12=300}},   --
        {value=2560000,re={p={{p1=20000,index=1}}},serverreward={props_p1=20000}},   --
        {value=3840000,re={p={{p1=100,index=1}}},serverreward={props_p1=100}},   --
        {value=5120000,re={p={{p1=30,index=1}}},serverreward={props_p1=30}},   --
        {value=6400000,re={p={{p10=2,index=1}}},serverreward={props_p10=2}},   --
        {value=7800000,re={p={{p6=20,index=1}}},serverreward={props_p6=20}},   --
        {value=8900000,re={p={{p11=100,index=1}}},serverreward={props_p11=100}},   --
        {value=10000000,re={p={{p5=5,index=1}}},serverreward={props_p5=5}},   --
    },
    
    --怪物配置
    -- main : 主属性
    -- mainrate : 主属性系数
    -- deputy : 副属性
    -- deputyrate : 主属性系数
    -- sec : 二级属性
    -- secrate : 二级属性系数
    -- defrate : 防御系数
    monstertype={
        {main={"ca"},mainrate=0.45,deputy={"da","dg","cr","vt"},deputyrate=0.1,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
        {main={"da"},mainrate=0.45,deputy={"dg","cr","vt","ca"},deputyrate=0.1,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
        {main={"dg"},mainrate=0.45,deputy={"da","cr","vt","ca"},deputyrate=0.1,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
        {main={"cr"},mainrate=0.45,deputy={"da","dg","vt","ca"},deputyrate=0.1,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
        {main={"vt"},mainrate=0.45,deputy={"da","dg","cr","ca"},deputyrate=0.1,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
        {deputy={"da","dg","cr","vt","ca"},deputyrate=0.2,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.5},   --
        {deputy={"da","dg","cr","vt","ca"},deputyrate=0.3,sec={"ada","abs","adg","acr","avt","aca"},secrate=0.58,defrate=0.36},   --
    },
    
    --第一属性
    firsts={"da","bs","dg","cr","vt","ca"},
    
    --第二属性
    secs={"ada","abs","adg","acr","avt","aca"},
    
    --怪物攻击力：百分比伤害
    atkp={0.095,0.105},
    
    --怪物生命值：固定值
    hp=100000000,
    
    --最大回合数
    maxround=20,
    
}

return crazyboss
