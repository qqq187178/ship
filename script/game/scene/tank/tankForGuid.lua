tankForGuid={
   container,
   sprite, --坦克图片
   shellSp, --子弹
   tid,
   num, --剩余坦克数量
   isSpace, --坦克站位，因为此位置没有坦克
   pos,
   area,
   isG,--是否是G 红色子弹效果
   --30度角
   leftDownPos={ccp(242,126),ccp(173,373),ccp(441,242)}, --左下角6个坦克位置

   rightTopPos={ccp(260,820),ccp(131,774),ccp(145,638),ccp(336,682),ccp(445,808),ccp(523,689),ccp(530,580),ccp(360,550)}, --右上角6个坦克位置

   leftDownShellEndPos={ccp(640,713),ccp(640,542),ccp(640,383),ccp(640,560),ccp(640,415),ccp(640,273)}, --左方每个坦克的子弹终点值,6个

   rightTopShellEndPos={ccp(-40,560),ccp(-40,415),ccp(-40,250),ccp(-40,668),ccp(0,535),ccp(0,380)}, --右方每个坦克的子弹终点值,6个
   tankPosition=nil,
   randMoveDirect=1, --1:前进 -1:后退
   randMove=false,
   tickIndex=0,
   randPosition,
   inBattle=false,
   fireNum=0, --开火次数
   fireNum2 = 0, -- 第二种开火方式的开火次数
   tankNumSp, --坦克数量容器
   tankNumLb, --坦克数量label
   
   beAttackedEffectFrameCount={[1]=21,[2]=36,[4]=16,[8]=20},
   beAttackedEffectScale={[1]=1,[2]=0.8,[4]=0.9,[8]=0.95,1,1},
   tankRippleScale={[1]=1,[2]=1,[4]=1,[8]=1.5},
   attackType={   [10001]=1,  [10002]=3,  [10003]=3,  [10004]=3,  [10005]=3,  [10011]=1,  [10012]=1,  [10013]=1,  [10014]=1,  [10015]=1,  [10021]=1,  [10022]=2,  [10023]=2,  [10024]=2,  [10025]=2,  [10031]=6,  [10032]=6,  [10033]=6,  [10034]=6,  [10035]=6,  [10041]=2,  [10042]=2,  [10043]=2,  [10044]=2,  [10045]=2,  [10051]=1,  [10052]=1,  [10053]=1,  [10054]=1,  [10055]=1,  [10061]=2,  [10062]=2,  [10063]=2,  [10064]=2,  [10065]=2,  [10071]=3,  [10072]=3,  [10073]=3,  [10074]=3,  [10075]=3,  [10081]=6,  [10082]=6,  [10083]=6,  [10084]=6,  [10085]=6, [10006]=3,[10016]=1, [10026]=2,[10036]=6,[10093]=3,[10103]=1,[10113]=1,[10123]=3,[10007]=3,[10017]=1, [10027]=2,[10037]=6,[10094]=3,[10114]=1,[10124]=3, [20153]=6,[20154]=6,[20155]=6,[10095]=3,[20055]=1,[20065]=2,[20115]=1,[20125]=3,[99998]=6, [99999]=6},--(轻型战列舰、轻型护卫舰、轻型潜艇的攻击类型是单体，除此以外所有的战列舰的攻击类型都是横排（3）、所有的护卫舰的攻击类型都是纵排（2）、所有潜艇的攻击类型都是单体（1）、所有航母的攻击类型都是全体（6）)
   l_tankBulletRotate={ [10001]=30, [10002]=30, [10003]=30, [10004]=30, [10005]=30, [10011]=30, [10012]=30, [10013]=30, [10014]=30, [10015]=30, [10021]=41.77, [10022]=41.77, [10023]=39.68, [10024]=39.68, [10025]=40.3,  [10031]=45, [10032]=45, [10033]=45, [10034]=45, [10035]=45, [10041]=30, [10042]=30, [10043]=30, [10044]=30, [10045]=30, [10051]=30, [10052]=30, [10053]=30, [10054]=30, [10055]=30, [10061]=53.68, [10062]=53.68, [10063]=53.68, [10064]=53.68, [10065]=53.68, [10071]=30, [10072]=30, [10073]=30, [10074]=30, [10075]=30, [10081]=45, [10082]=45, [10083]=45, [10084]=45, [10085]=45,[10006]=30,[10016]=30,[10026]=40.3,[10036]=45, [10093]=30,[10103]=30,[10113]=30,[10123]=30,[10007]=30,[10017]=30,[10027]=40.3,[10037]=45, [10094]=30, [10114]=30, [10124]=30,[20153]=45,[20154]=45,[20155]=45, [10095]=30,[20055]=30,[20065]=30,[20115]=30,[20125]=30,[99998]=45, [99999]=45},  --右方向上旋转为正数 控制子弹飞行角度
   r_tankBulletRotate={ [10001]=-150,  [10002]=-150,  [10003]=-150,  [10004]=-150,  [10005]=-150,  [10011]=-150,  [10012]=-150,  [10013]=-150,  [10014]=-150,  [10015]=-150,  [10021]=180,   [10022]=185,   [10023]=190,   [10024]=190,   [10025]=190,   [10031]=180,   [10032]=190,   [10033]=190,   [10034]=190,   [10035]=190,   [10041]=-150,  [10042]=-150,  [10043]=-150,  [10044]=-150,  [10045]=-150,  [10051]=-150,  [10052]=-150,  [10053]=-150,  [10054]=-150,  [10055]=-150,  [10061]=180,   [10062]=180,   [10063]=180,   [10064]=180,   [10065]=180,   [10071]=-150,  [10072]=-150,  [10073]=-150,  [10074]=-150,  [10075]=-150,  [10081]=180,   [10082]=190,   [10083]=190,   [10084]=190,   [10085]=190,[10006]=-150,[10016]=-150, [10026]=190,[10036]=190,[10093]=-150, [10103]=-150,[10113]=-150,[10123]=-150,[10007]=-150,[10017]=-150, [10027]=190,[10037]=190, [10094]=-150, [10114]=-150, [10124]=-150, [20153]=190, [20154]=190,[20155]=190, [10095]=-150,[20055]=-150,[20065]=-150,[20115]=-150,[20125]=-150, [99998]=190, [99999]=190},

   leftDownShellStartPos={ [10001]={ccp(80,0),ccp(-5,53),ccp(-33,43)},  [10002]={ccp(75,10),ccp(45,40),ccp(-15,50)},  [10003]={ccp(80,0),ccp(45,20),ccp(-20,40)},  [10004]={ccp(75,10),ccp(50,15),ccp(-20,50)},  [10005]={ccp(90,10),ccp(25,40),ccp(-10,60)},  [10011]=ccp(42,35),  [10012]=ccp(42,35),  [10013]=ccp(42,35),  [10014]=ccp(42,35),  [10015]=ccp(42,35),  [10021]={ccp(-16,50),ccp(-27,-13-10)}, [10022]={ccp(-7,33),ccp(-19,39-10)}, [10023]={ccp(45,-12),ccp(31,-1-10)}, [10024]={ccp(-14,27),ccp(-29,38-10)}, [10025]={ccp(-9,26),ccp(-30,32-10)}, [10031]=ccp(-70,-45),  [10032]=ccp(-70,-45),  [10033]=ccp(-70,-45),  [10034]=ccp(-70,-45),  [10035]=ccp(-70,-45),  [10041]=ccp(80,50),  [10042]=ccp(80,50),  [10043]={ccp(-20,43),ccp(-39,52-10)},  [10044]={ccp(-42,44),ccp(-55,51-10)},  [10045]={ccp(3,14),ccp(-42,35-10)},  [10051]=ccp(80,50),  [10052]=ccp(80,50),  [10053]=ccp(80,50),  [10054]=ccp(80,50),  [10055]=ccp(80,50),  [10061]=ccp(80,85),  [10062]=ccp(80,85),  [10063]={ccp(-29,38),ccp(-57,50-10)},  [10064]={ccp(-18,25),ccp(-61,46-10)},  [10065]=ccp(80,85),  [10071]=ccp(80,60),  [10072]=ccp(80,60),  [10073]={ccp(80,-25),ccp(-35,50),ccp(-55,55)},  [10074]={ccp(75,-15),ccp(-40,55),ccp(-60,60)},  [10075]={ccp(70,5),ccp(-5,40),ccp(-15,50)},  [10081]=ccp(40,50),  [10082]=ccp(-70,-45), [10083]=ccp(84,75),  [10084]=ccp(84,78),  [10085]=ccp(90,87),[10006]={ccp(65,-15),ccp(-5,53),ccp(-33,43)},[10016]=ccp(42,35), [10026]={ccp(-33,31),ccp(-67,44-10)}, [10036]={ccp(92,-5),ccp(65,5),ccp(-45,60)}, [10093]={ccp(75,-17),ccp(57,-2),ccp(-45,45)},[10103]=ccp(80,50),[10113]=ccp(80,50),[10123]={ccp(92,-5),ccp(65,5),ccp(-45,60)},[10007]={ccp(75,-0),ccp(-30,40),ccp(-65,55)},[10017]=ccp(42,35), [10027]={ccp(-52,30),ccp(-77,50-10)}, [10037]=ccp(92,-5), [10094]={ccp(100,5),ccp(35,35),ccp(-20,60)},  [10114]=ccp(42,35), [10124]={ccp(90,0),ccp(25,45),ccp(-35,70)},[20153]=ccp(-70,-45), [20154]=ccp(-70,-45),[20155]=ccp(-70,-45), [10095]={ccp(55,-10),ccp(35,0),ccp(-28,40)},[20055]=ccp(42,35),[20065]={ccp(20,5),ccp(-42,42-10)},[20115]=ccp(42,35),[20125]={ccp(55,-10),ccp(-40,35),ccp(-55,45)}, [99998]={ccp(80,-25),ccp(-35,50),ccp(-55,55),ccp(-105,55)}, [99999]={ccp(80,-25),ccp(-35,50),ccp(-55,55),ccp(-105,55)}},--每个坦克子弹相对坦克本身的坐标偏移 [10026]=ccp(-62,21)
   rightTopShellStartPos={ [10001]={ccp(-90,5),ccp(5,-53),ccp(25,-43)},  [10002]={ccp(-90,5),ccp(-50,-5),ccp(-10,-35)},  [10003]={ccp(-90,5),ccp(-70,-15),ccp(15,-45)},  [10004]={ccp(-90,5),ccp(-45,-10),ccp(5,-35)},  [10005]={ccp(-100,5),ccp(-35,-15),ccp(5,-35)},   [10011]=ccp(-40,-35),   [10012]=ccp(-40,-35),   [10013]=ccp(-40,-35),   [10014]=ccp(-40,-35),   [10015]=ccp(-40,-35),   [10021]={ccp(34,0),ccp(43,-5)}, [10022]={ccp(21,-3),ccp(26,-11)}, [10023]={ccp(-49,36),ccp(-28,30)}, [10024]={ccp(27,-10),ccp(50,-15)}, [10025]={ccp(19,-9),ccp(44,-14)}, [10031]=ccp(70,55), [10032]=ccp(70,55), [10033]=ccp(70,55), [10034]=ccp(70,55), [10035]=ccp(70,55), [10041]=ccp(-80,-30),   [10042]=ccp(-80,-30),   [10043]={ccp(13,4),ccp(27,-2)},   [10044]={ccp(45,4),ccp(58,-2)},   [10045]={ccp(-6,6),ccp(41,-5)},   [10051]=ccp(-80,-30),   [10052]=ccp(-80,-30),   [10053]=ccp(-80,-30),   [10054]=ccp(-80,-30),   [10055]=ccp(-80,-30),   [10061]=ccp(-80,20), [10062]=ccp(-80,20), [10063]={ccp(20,-2),ccp(49,-7)}, [10064]={ccp(17,9),ccp( 59,-11)}, [10065]=ccp(-80,20), [10071]=ccp(-80,-30),   [10072]=ccp(-80,-30),   [10073]={ccp(-65,20),ccp(35,-30),ccp(55,-40)},   [10074]={ccp(-75,20),ccp(30,-30),ccp(60,-40)},   [10075]={ccp(-80,0),ccp(-10,-40),ccp(5,-45)},   [10081]=ccp(-10,35), [10082]=ccp(70,55), [10083]=ccp(-14,27), [10084]=ccp(-45,15), [10085]=ccp(-50,25),[10006]={ccp(-65,15),ccp(5,-53),ccp(25,-43)}, [10016]=ccp(-40,-35),[10026]={ccp(24,-1),ccp(60,-30)},[10036]={ccp(-90,35),ccp(-65,20),ccp(40,-40)},[10093]={ccp(-76,10),ccp(-65,5),ccp(45,-55)},[10103]=ccp(-80,-30),[10113]=ccp(-80,-30),[10123]={ccp(-90,35),ccp(-65,20),ccp(40,-40)},[10007]={ccp(-85,25),ccp(-15,-13),ccp(45,-35)}, [10017]=ccp(-40,-35),[10027]={ccp(51,-15),ccp(75,-26)},[10037]=ccp(-90,35),[10094]={ccp(-110,10),ccp(-45,-15),ccp(15,-35)},[10114]=ccp(-80,-30), [10124]={ccp(-100,10),ccp(-30,-30),ccp(40,-55)},[20153]=ccp(70,55), [20154]=ccp(70,55),[20155]=ccp(70,55),[10095]={ccp(-60,10),ccp(-45,0),ccp(30,-30)},[20055]=ccp(-80,-30),[20065]={ccp(-22,31),ccp(39,8)},[20115]=ccp(-80,-30),[20125]={ccp(-60,10),ccp(30,-25),ccp(55,-40)}, [99998]={ccp(-65,20),ccp(-5,-30),ccp(35,-30),ccp(55,-40),ccp(105,-40),ccp(155,-40)},[99999]={ccp(-65,20),ccp(-5,-30),ccp(35,-30),ccp(55,-40),ccp(105,-40),ccp(155,-40)} },--每个坦克子弹相对坦克本身的坐标偏移[10026]=ccp(28,30)
   
   rtankFirePos={ [10001]={ccp(-80,0),ccp(5,-53),ccp(25,-43)},   [10002]={ccp(-80,0),ccp(-45,-15),ccp(5,-35)},   [10003]={ccp(-95,15),ccp(-55,-10),ccp(25,-40)},   [10004]={ccp(-90,5),ccp(-45,-20),ccp(15,-35)},   [10005]={ccp(-90,5),ccp(-25,-15),ccp(5,-40)},   [10011]=ccp(-70,-20),   [10012]=ccp(-70,-20),   [10013]=ccp(-70,-20),   [10014]=ccp(-70,-20),   [10015]=ccp(-70,-20),   [10021]=ccp(-27,-8), [10022]=ccp(-70,40), [10023]=ccp(-70,40), [10024]=ccp(-70,40), [10025]=ccp(-70,40), [10031]=ccp(-50,25), [10032]=ccp(-50,25), [10033]=ccp(-50,25), [10034]=ccp(-50,25), [10035]=ccp(-50,25), [10041]=ccp(-70,-20),   [10042]=ccp(-70,-20),   [10043]={ccp(-70,-20),ccp(-40,-20)},   [10044]={ccp(40,30),ccp(50,40)},   [10045]={ccp(40,30),ccp(50,40)},   [10051]=ccp(-70,-20),   [10052]=ccp(-70,-20),   [10053]=ccp(-70,-20),   [10054]=ccp(-70,-20),   [10055]=ccp(-70,-20),   [10061]=ccp(-70,10), [10062]=ccp(-70,10), [10063]={ccp(40,30),ccp(50,40)}, [10064]=ccp(-70,10), [10065]=ccp(-70,10), [10071]=ccp(-70,-20),   [10072]=ccp(-70,-20),   [10073]={ccp(-90,10),ccp(10,-40),ccp(30,-50)},   [10074]={ccp(-95,20),ccp(10,-40),ccp(35,-45)},   [10075]={ccp(-80,0),ccp(-10,-40),ccp(5,-45)},   [10081]=ccp(-70,-20),   [10082]=ccp(-50,25), [10083]=ccp(-70,-20),   [10084]=ccp(-70,-20),   [10085]=ccp(-70,-20),[10006]={ccp(-65,15),ccp(5,-53),ccp(25,-43)}, [10016]=ccp(-70,-20),[10026]={ccp(-136,8),ccp(-36,8)},[10036]={ccp(-115,20),ccp(-90,10),ccp(20,-50)},[10093]={ccp(-100,5),ccp(-85,0),ccp(25,-60)},[10103]=ccp(-70,-20),[10113]=ccp(-70,-20),[10123]={ccp(-115,20),ccp(-90,10),ccp(20,-50)},[10007]={ccp(-85,15),ccp(-35,-23),ccp(25,-43)}, [10017]=ccp(-70,-20),[10027]={ccp(-136,8),ccp(-36,8)},[10037]=ccp(-115,20),[10094]={ccp(-110,10),ccp(-45,-15),ccp(15,-35)}, [10114]=ccp(-70,-20), [10124]={ccp(-100,10),ccp(-30,-30),ccp(40,-55)},[20153]=ccp(-50,25), [20154]=ccp(-50,25), [20155]=ccp(-50,25), [10095]={ccp(-75,5),ccp(-55,-2),ccp(15,-32)},[20055]=ccp(-70,-20),[20065]={ccp(40,30),ccp(50,40)},[20115]=ccp(-70,-20),[20125]={ccp(-85,10),ccp(12,-35),ccp(33,-45)},[99998]={ccp(-100,5),ccp(-85,0),ccp(25,-60),ccp(65,-60)}, [99999]={ccp(-100,5),ccp(-85,0),ccp(25,-60),ccp(65,-60)}},--右边坦克开火动画位置
   ltankFirePos={ [10001]={ccp(100,0),ccp(-5,53),ccp(-33,43)},  [10002]={ccp(90,0),ccp(45,25),ccp(-5,40)},  [10003]={ccp(90,0),ccp(65,15),ccp(-10,40)},  [10004]={ccp(95,5),ccp(55,20),ccp(0,50)},  [10005]={ccp(100,5),ccp(55,25),ccp(0,45)},  [10011]=ccp(80,50),  [10012]=ccp(80,50),  [10013]=ccp(80,50),  [10014]=ccp(80,50),  [10015]=ccp(80,50),  [10021]=ccp(22,28),  [10022]=ccp(80,100), [10023]=ccp(80,93),  [10024]=ccp(80,100), [10025]=ccp(80,100), [10031]=ccp(85,70),  [10032]=ccp(85,70),  [10033]=ccp(85,70),  [10034]=ccp(85,70),  [10035]=ccp(85,70),  [10041]=ccp(80,50),  [10042]=ccp(80,50),  [10043]={ccp(80,50),ccp(50,50)},  [10044]={ccp(-65,0),ccp(-80,10)},  [10045]={ccp(-65,0),ccp(-80,10)},  [10051]=ccp(80,50),  [10052]=ccp(80,50),  [10053]=ccp(80,50),  [10054]=ccp(80,50),  [10055]=ccp(80,50),  [10061]=ccp(80,75),  [10062]=ccp(80,75),  [10063]={ccp(-65,0),ccp(-80,10)},  [10064]=ccp(80,75),  [10065]=ccp(80,75),  [10071]=ccp(80,60),  [10072]=ccp(80,60),  [10073]={ccp(105,-5),ccp(-5,60),ccp(-30,70)},  [10074]={ccp(105,-5),ccp(-5,60),ccp(-30,70)},  [10075]={ccp(70,5),ccp(-5,40),ccp(-15,50)},  [10081]=ccp(40,50),  [10082]=ccp(85,70),  [10083]=ccp(65,55),  [10084]=ccp(80,63),  [10085]=ccp(85,70) ,[10006]={ccp(65,-15),ccp(-5,53),ccp(-33,43)}, [10016]=ccp(80,50),[10026]={ccp(-55,36),ccp(25,36)},[10036]={ccp(117,0),ccp(90,15),ccp(-15,70)}, [10093]={ccp(100,-5),ccp(82,10),ccp(-20,50)},[10103]=ccp(80,50),[10113]=ccp(80,50),[10123]={ccp(117,0),ccp(90,15),ccp(-15,70)},[10007]={ccp(100,10),ccp(0,45),ccp(-35,65)}, [10017]=ccp(80,50),[10027]={ccp(-55,36),ccp(25,36)},[10037]=ccp(117,0),[10094]={ccp(100,5),ccp(35,35),ccp(-20,60)}, [10114]=ccp(80,50), [10124]={ccp(90,0),ccp(25,45),ccp(-35,70)},[20153]=ccp(85,70),  [20154]=ccp(85,70), [20155]=ccp(85,70),  [10095]={ccp(75,5),ccp(60,16),ccp(-10,50)},[20055]=ccp(80,50),[20065]={ccp(-65,0),ccp(-80,10)},[20115]=ccp(80,50),[20125]={ccp(70,5),ccp(-12,48),ccp(-26,55)},[99998]=ccp(85,70), [99999]=ccp(85,70)},--左边坦克开火动画位置
      
    tankBulletCfg={[1]={"paodan.png","paodan.png"},[2]={"yulei.png","yulei.png"},[4]={"newDaoDan_1.png","newDaoDan_1.png"},[8]={"plane1_1.png","plane2_1.png"}},
    --爆炸动画偏移
    bombPos={[1]={ccp(5,5)},[2]={ccp(-5,0)},[4]={ccp(-10,-5)},[8]={ccp(0,0)}},
}



--实例化一个坦克 tid:坦克类型(1-20),num:坦克数量 pos:坦克位置1-6  area:坦克所在的区域 1：右上角 2:左下角
function tankForGuid:new(tid,num,pos,area,isSpace,parent)
    local nc={

    }
    setmetatable(nc,self)
    self.__index=self
    nc.tid=tid
    nc.num=num--这里没有用
    nc.pos=pos
    nc.area=area
    nc.isSpace=isSpace
    nc.tickIndex=pos*7+(pos+13)*20
    nc.parent=parent
    nc.warSpeed=1.5
    nc:init()
    return nc
end

function tankForGuid:init()
    if self.parent ~= nil and self.parent.warSpeed ~= nil then
      self.warSpeed = self.parent.warSpeed
    end
    self.tankId=tonumber(RemoveFirstChar(self.tid))
    self.tid=GetTankOrderByTankId(tonumber(RemoveFirstChar(self.tid)))
   
    self.container=CCNode:create()
    local tankFrameName="t"..self.tid.."_1.png" --第5层
    self.sprite=CCSprite:createWithSpriteFrameName(tankFrameName)
    self.container:addChild(self.sprite,5) --坦克本身
    self.container:setScale(1)--0.5--1
   
   -- 船身底下的水波
   if self.tankId == 99998 or self.tankId == 99999 then
      self.sprite:setCascadeColorEnabled(true)
      for i=1,3 do
         local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
         particleS:setPositionType(kCCPositionTypeGrouped)
         particleS:setPosition(-360+i * 150, - i * 80 + 130)
         self.container:addChild(particleS,1)
         particleS:setScale(self.tankRippleScale[tonumber(tankCfg[self.tankId].type)])
      end
   else
      local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
      particleS:setPositionType(kCCPositionTypeGrouped)
      particleS:setPosition(0,0)
      self.container:addChild(particleS,1)
      particleS:setScale(self.tankRippleScale[tonumber(tankCfg[self.tankId].type)])
   end


   local function inEnd()
        self.container:stopAllActions()
        self.inBattle=true
   end
   if self.area==1 then
      local stPos=self.rightTopPos[self.pos]
      self.container:setPosition(stPos)
      self.tankPosition=stPos
      self.randPosition=stPos
   else
        local stPos=self.leftDownPos[self.pos]

        self.container:setPosition(ccp(stPos.x+600,stPos.y-500))--ccp(stPos.x-120,stPos.y+75)
        self.tankPosition=stPos
        self.randPosition=stPos

        local inMvTo=CCMoveTo:create(2,self.tankPosition)
        local ffunc=CCCallFuncN:create(inEnd)
        local fseq  = CCSequence:createWithTwoActions(inMvTo,ffunc)
        self.container:runAction(fseq)
   end
   
   if self.parent.tankLayer then
     self.parent.tankLayer:addChild(self.container,2) --添加到战场
   end
end


function tankForGuid:quit(endCallBack)
    if self.area==1 then
    else
        local function inEnd()
            self.container:stopAllActions()
            if endCallBack then
              endCallBack()
            end
        end
        local inMvTo=CCMoveTo:create(2,ccp(self.tankPosition.x+600,self.tankPosition.y-500))
        local ffunc=CCCallFuncN:create(inEnd)
        local fseq  = CCSequence:createWithTwoActions(inMvTo,ffunc)
        self.container:runAction(fseq)
    end
end

function tankForGuid:setDestroyColor(isRed)
   for i=1,6 do
      local sp1 = tolua.cast(self.sprite:getChildByTag(1010+i),"CCSprite")
      if sp1~=nil then
         if isRed then
            sp1:setColor(G_ColorRed)
         else
            sp1:setColor(G_ColorWhite)
         end
      end
   end
end
--rate:开火动画频率 fireNum:开火次数
function tankForGuid:fire(rate,fireNum,norecord)
    if self.parent and self.parent.isBattleEnd == true then
      do return end
    end
    -- print("tank:fire: ", self.tankId, self.fireNum,self.fireNum2)
    local tankTypeIndex=1
    if tankCfg[self.tankId].type=="1" then
       PlayEffect(audioCfg.tank_1)
       tankTypeIndex=1
    elseif tankCfg[self.tankId].type=="2" then
       PlayEffect(audioCfg.tank_2)
       tankTypeIndex=2
    elseif tankCfg[self.tankId].type=="4" then
       PlayEffect(audioCfg.tank_3)
       tankTypeIndex=3
    elseif tankCfg[self.tankId].type=="8" then
       PlayEffect(audioCfg.tank_4)
       tankTypeIndex=4
    end

    if self.tankId == 99998 or self.tankId == 99999 then
      tankTypeIndex=1
    end

    if self.compSp then
      self.compSp:removeFromParentAndCleanup(true)
      self.compSp=nil
    end
    self.compSp = CCSprite:createWithSpriteFrameName("Comp1_1.png")
    local compArr=CCArray:create()
    for kk=1,24 do
        local nameStr="Comp1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        compArr:addObject(frame)
    end
    local function compCallback( ... )
      self.compSp:stopAllActions()
      self.compSp:removeFromParentAndCleanup(true)
      self.compSp=nil
    end
    local animation=CCAnimation:createWithSpriteFrames(compArr)
    animation:setDelayPerUnit(0.05/self.warSpeed)
    local animate=CCAnimate:create(animation)
    local compfunc = CCCallFunc:create(compCallback)
    local sArr =CCArray:create()
    sArr:addObject(animate)
    sArr:addObject(compfunc)
    local seq = CCSequence:create(sArr)
    self.compSp:runAction(seq)
    self.compSp:setScale(2)

    self.container:addChild(self.compSp,1)
   
    if tankCfg[self.tankId].type=="8" then
        self:fireForMissile(rate,fireNum,norecord)
    end
    --************以下代码是开火动画
   --只有战列舰和世界Boss船才有开火动画
   if tankCfg[self.tankId].type=="1" or  tankTypeIndex == 1 then

      if self.firePosNum== nil then
         self.firePosNum=0
      end
      self.firePosNum=tonumber(self.firePosNum)+1

      local tankFireFrameName="newFire"..tankTypeIndex.."_1.png" --开火动画
      local tankFireSp=CCSprite:createWithSpriteFrameName(tankFireFrameName)

      local fireArr=CCArray:create()
       for kk=1,20 do
           local nameStr="newFire"..tankTypeIndex.."_"..kk..".png"
           local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
           fireArr:addObject(frame)
      end
      local animation=CCAnimation:createWithSpriteFrames(fireArr)

      if rate==nil then
        animation:setDelayPerUnit(0.05/self.warSpeed)
      else
        animation:setDelayPerUnit(rate/self.warSpeed)
      end

      local animate=CCAnimate:create(animation)
      tankFireSp:setPosition(ccp(0,0))
      if self.tankId == 99998 or self.tankId == 99999 then
         self.sprite:addChild(tankFireSp,7)
      else
         self.container:addChild(tankFireSp,7) --开火动画
      end

      if self.tankId == 99998 or self.tankId == 99999 then
        local firePos-- boss 开炮坐标
        if self.area == 1 then
          firePos = {ccp(116,235),ccp(188,197),ccp(234,176),ccp(306,138)}
          local firePosIndex = SizeOfTable(firePos)-self.fireNum2+1
          if firePosIndex < 1 then
             firePosIndex = 1
          end

          if firePosIndex > SizeOfTable(firePos) then
             firePosIndex = SizeOfTable(firePos)
          end
          tankFireSp:setPosition(firePos[firePosIndex])
          local brato=180-(self.r_tankBulletRotate[self.tankId]<0 and (360+self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
          tankFireSp:setRotation(brato)
        else
          firePos = {ccp(116+60,235+30),ccp(188+60,197+30),ccp(234+60,176+30),ccp(306+60,138+30)}
          local firePosIndex = SizeOfTable(firePos)-self.fireNum2+1
          if firePosIndex < 1 then
             firePosIndex = 1
          end

          if firePosIndex > SizeOfTable(firePos) then
             firePosIndex = SizeOfTable(firePos)
          end
          tankFireSp:setPosition(firePos[firePosIndex])
          local brato=0-(self.r_tankBulletRotate[self.tankId]<0 and (360+self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
          tankFireSp:setRotation(brato)
        end
      else--普通船
        if self.area==1 then
            tankFireSp:setPosition(self.rtankFirePos[self.tankId][self.firePosNum])
            local brato=180-(self.r_tankBulletRotate[self.tankId]<0 and (360+self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
            tankFireSp:setRotation(brato)
        elseif  self.area==2 then --左方坦克
            tankFireSp:setPosition(self.ltankFirePos[self.tankId][self.firePosNum])
            local brato=0-(self.r_tankBulletRotate[self.tankId]<0 and (360+self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
            tankFireSp:setRotation(brato)
        end
      end

      local function removeFireSp()
          tankFireSp:removeFromParentAndCleanup(true)
          tankFireSp=nil
      end
      local  ffunc=CCCallFuncN:create(removeFireSp)
      local  fseq=CCSequence:createWithTwoActions(animate,ffunc)
      tankFireSp:runAction(fseq)
      tankFireSp:setScale(0.8)


      if self.tankId ~= 99998 and self.tankId ~= 99999 then
        local fireWave = CCSprite:createWithSpriteFrameName("newFireWave1_1.png")
        local fireWaveArr=CCArray:create()
        for kk=1,27 do
             local nameStr="newFireWave1_"..kk..".png"
             local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
             fireWaveArr:addObject(frame)
        end
        local fireWaveAnimation=CCAnimation:createWithSpriteFrames(fireWaveArr)
        if rate==nil then
          fireWaveAnimation:setDelayPerUnit(0.05/self.parent.warSpeed)
        else
          fireWaveAnimation:setDelayPerUnit(rate/self.parent.warSpeed)
        end
        self.container:addChild(fireWave,3)
        fireWave:setPosition(tankFireSp:getPosition())
        fireWave:setRotation(tankFireSp:getRotation())

        local function removeFireWaveSp()
            fireWave:removeFromParentAndCleanup(true)
            fireWave=nil
        end
        local ffunc=CCCallFuncN:create(removeFireWaveSp)
        local fireWaveAnimate=CCAnimate:create(fireWaveAnimation)
        local fseq=CCSequence:createWithTwoActions(fireWaveAnimate,ffunc)
        fireWave:runAction(fseq)
      end

      local function delayFire()
          if self.parent and self.parent.isBattleEnd == true then
            do return end
          end
          if self.fireNum>0 then
               self:fire(0.04,0,true)
               self.fireNum=self.fireNum-1
          end
          if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum2>0 then
               self:fire(0.04,0,true)
               self.fireNum2=self.fireNum2-1
          end
      end

      local delay = CCDelayTime:create(0.15/self.warSpeed)
      local delayFun = CCCallFunc:create(delayFire)
      local arr = CCArray:create()
      arr:addObject(delay)
      arr:addObject(delayFun)
      local seq = CCSequence:create(arr)
      self.container:runAction(seq)
   end  
   
   --************以上代码是开火动画
end

function tankForGuid:fireForMissile(rate,fireNum,norecord)
    if self.parent and self.parent.isBattleEnd == true then
      do return end
    end
    if norecord==nil then
         self.fireNum=6
    end

   if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum < 1 then
      do
         return
      end
   end

   local bulletframeName
   if self.area==2 then
      bulletframeName="plane1_1.png"
   else
      bulletframeName="plane2_1.png"
   end

   local m_shellSp=CCSprite:createWithSpriteFrameName(bulletframeName)
   m_shellSp:setAnchorPoint(ccp(0.5,0.5))

   --以下设置子弹
   local shellMVto
   local shellMV
   if self.area==1 then
         local stPosX,stPosY=self.rightTopPos[self.pos].x,self.rightTopPos[self.pos].y
         stPosX=stPosX
         stPosY=stPosY+15

         if self.tankId == 99998 or self.tankId == 99999 then
            stPosX = stPosX + 110
            stPosY = stPosY + 15 -- 55
         end

         m_shellSp:setPosition(ccp(stPosX,stPosY))
         -- print("开始飞机: ", self.pos, stPosX,stPosY)
         local bulletAimPos=ccp(0,0)
         local bulletAng=self.r_tankBulletRotate[self.tankId] --子弹旋转角度
         local midPos = ccp(0,0)
         midPos.x=stPosX-77
         midPos.y=stPosY+45
         if self.tankId == 99998 or self.tankId == 99999 then
            midPos.x=stPosX-217
            midPos.y=stPosY+165
         end
         bulletAimPos.y=stPosY+300
         bulletAimPos.x=stPosX-500

         m_shellSp:setRotation(100)
         if self.parent and self.parent.shellLayer then
            self.parent.shellLayer:addChild(m_shellSp,30)
            shellMVto=CCMoveTo:create(0.2/self.warSpeed,midPos)--从船头到船尾
            shellMV=CCMoveTo:create(0.2/self.warSpeed,bulletAimPos)
         end
   else
      local stPosX,stPosY=self.leftDownPos[self.pos].x,self.leftDownPos[self.pos].y
      stPosX=stPosX
      stPosY=stPosY+15
      m_shellSp:setPosition(ccp(stPosX,stPosY))
        
      local bulletAimPos=ccp(0,0)
      local bulletAng=self.l_tankBulletRotate[self.tankId] --子弹旋转角度
      local midPos = ccp(0,0)
      midPos.x=stPosX+77
      midPos.y=stPosY-45
      if self.tankId == 99998 or self.tankId == 99999 then
            midPos.x=stPosX+217
            midPos.y=stPosY-165
      end

      bulletAimPos.y=stPosY-250
      bulletAimPos.x=stPosX+550
      m_shellSp:setRotation(80)

      if self.parent and self.parent.shellLayer then
         self.parent.shellLayer:addChild(m_shellSp,30)
         shellMVto=CCMoveTo:create(0.2/self.parent.warSpeed,midPos)
         shellMV=CCMoveTo:create(0.2/self.parent.warSpeed,bulletAimPos)
      end
   end
   local function moveEnd()
        m_shellSp:removeFromParentAndCleanup(true)
        m_shellSp=nil
   end
   m_shellSp:setScale(0.5)
   local sArr = CCArray:create()
   local  ffunc=CCCallFuncN:create(moveEnd)
   sArr:addObject(shellMVto)
   sArr:addObject(shellMV)
   sArr:addObject(ffunc)
   local fseq = CCSequence:create(sArr)
    m_shellSp:runAction(fseq)
end

function tankForGuid:setFire(num)
    self.fireNum=num
    if self.tankId == 99998 or self.tankId == 99999 then
      self.fireNum2 = 4
    end
    self.firePosNum=0
end

function tankForGuid:tick()
    if self.parent and self.parent.isBattleEnd == true then
      do return end
    end
    self.tickIndex=self.tickIndex+1
    local fireRate=math.floor(25/self.warSpeed)
    if tankCfg[self.tankId].type=="8" then
        fireRate=math.floor(8/self.warSpeed)
    end
    if self.tickIndex%fireRate==0 then
        if self.fireNum>0 then
            self:fire(0.04,0,true)
            self.fireNum=self.fireNum-1
            if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum2>0 then
               self.fireNum2=self.fireNum2-1
            end
        end
    end
    if self.tankId == 99998 or self.tankId == 99999 then
      do
        return
      end
    end

    --下面是开炮时的位移效果
    if self.randMove==false then
        if self.tickIndex%60==0 then
            self.randMove=true
            self.container:stopAllActions()
            if (math.floor(self.tickIndex/60))%3==0 then
                self.randMoveDirect=-1
            else
                self.randMoveDirect=1
            end
           local mvTo
           if self.randPosition.x~=self.tankPosition.x or self.randPosition.y~=self.tankPosition.y then --返回原位置
             mvTo=CCMoveTo:create(1/self.warSpeed,self.tankPosition)
           else 
              local aimPoint=ccp(self.tankPosition.x,self.tankPosition.y+self.randMoveDirect*5)
              self.randPosition=aimPoint
              mvTo=CCMoveTo:create(1/self.warSpeed,aimPoint)
           end
           local function moveEnd()
              self.container:stopAllActions()
              if self.randPosition.x~=self.tankPosition.x or self.randPosition.y~=self.tankPosition.y then --返回原位置
                   self.randPosition=self.tankPosition
                   local fmv=CCMoveTo:create(1/self.warSpeed,self.tankPosition)
                   local  ffunc=CCCallFuncN:create(moveEnd)
                   local  fseq=CCSequence:createWithTwoActions(fmv,ffunc)
                   self.container:runAction(fseq)
              else
                   self.randMove=false
              end
           end
           local  func=CCCallFuncN:create(moveEnd)
           local  seq=CCSequence:createWithTwoActions(mvTo,func)
           self.container:runAction(seq)
        end
    end

end

-- 返回可用的坐标，（按照正常位置拍好的坐标和所有可用坐标的集合）
function tankForGuid:getCanUsePosForBoss(aimPos)
   local  stPosX,stPosY=aimPos.x,aimPos.y
   local stpos = {nil,nil,nil,nil,nil,nil}
   local stposD = {ccp(stPosX + 125,stPosY - 30),ccp(stPosX + 45,stPosY - 45),ccp(stPosX-23,stPosY - 5),ccp(stPosX-80,stPosY + 20),ccp(stPosX-155,stPosY + 53),ccp(stPosX-175,stPosY + 133)}
   local stPosClone = {}
   local posChangeId = {5,4,3,2,1,6}
   for i=1,6 do
       local index = posChangeId[i] 
       local pos = ccp(stposD[index].x,stposD[index].y)
       table.insert(stPosClone,pos)

       local pos2 = ccp(stposD[index].x,stposD[index].y)
       stpos[index] = pos2
   end
   return stpos, stPosClone
end


function tankForGuid:findPosForBoss(type,fireShellPos,stpos1,stpos2)
   if stpos1 == nil or stpos2 == nil then
      return nil
   end
   local function toFindRandom(index,tb)
      local index1 -- 最后计算出的位置
      local over = false
      local maxLen = SizeOfTable(tb)
      while over == false do
         local len = SizeOfTable(tb)
         if len > 0 then
            local r = math.random(1,len)-- 护卫舰有2个开炮位置
            local index2 = (index - 1) * maxLen + tb[r]
            table.remove(tb,r)
            if stpos1[index2] ~= nil then
               index1 = index2
               over = true
            end
         else
            over = true
         end
      end
      return index1
   end

   local posIndexForBoss
   if fireShellPos ~= nil then
      local function toFindFirst(findIndex)
         local theIndex = toFindRandom(findIndex,{1,2}) -- 寻找的位置
         if theIndex == nil then
            if findIndex == 1 then
               theIndex = toFindRandom(2,{1,2})
               if theIndex == nil then
                  theIndex = toFindRandom(3,{1,2})
               end
            elseif findIndex == 2 then
               theIndex = toFindRandom(3,{1,2})
               if theIndex == nil then
                  theIndex = toFindRandom(1,{1,2})
               end
            elseif findIndex == 3 then
               theIndex = toFindRandom(2,{1,2})
               if theIndex == nil then
                  theIndex = toFindRandom(1,{1,2})
               end
            end
         end
         return theIndex
      end

      if tankCfg[type].type=="1" then

         local theIndex = toFindFirst(fireShellPos)-- 从开火位置开始寻找

         if theIndex ~= nil then
            posIndexForBoss = theIndex
         else
            local r = math.random(1,SizeOfTable(stpos2))
            local pos = stpos2[r]
            for k,v in pairs(stpos1) do
               if v and v.x == pos.x and v.y == pos.y then
                  posIndexForBoss = k
               end
            end
         end
      elseif  tankCfg[type].type=="4" then
         local findIndex = fireShellPos -- 从开火位置开始寻找
         local theIndex -- 寻找的位置
         -- 先寻找自己区域内的
         
         theIndex = toFindRandom(fireShellPos,{1,2,3})
         if theIndex == nil then
            if fireShellPos == 1 then
               theIndex = toFindRandom(2,{1,2,3})
            elseif fireShellPos == 2 then
               theIndex = toFindRandom(1,{1,2,3})
            end
         end

         if theIndex ~= nil then
            posIndexForBoss = theIndex
         else
            local r = math.random(1,SizeOfTable(stpos2))
            local pos = stpos2[r]
            for k,v in pairs(stpos1) do
               if v and v.x == pos.x and v.y == pos.y then
                  posIndexForBoss = k
               end
            end
         end    
      else
         local r = math.random(1,SizeOfTable(stpos2))
         local pos = stpos2[r]
         for k,v in pairs(stpos1) do
            if v and v.x == pos.x and v.y == pos.y then
               posIndexForBoss = k
            end
         end
      end
   else
      local r = math.random(1,SizeOfTable(stpos2))
      local pos = stpos2[r]
      for k,v in pairs(stpos1) do
         if v and v.x == pos.x and v.y == pos.y then
            posIndexForBoss = k
         end
      end
   end
   return posIndexForBoss
end

--坦克被攻击 delay:延时时长 type:坦克编号 life:扣除血量 data:被攻击的数据 data数据格式 23-4 或 23  kzhz:空中轰炸  beAttackerData:被攻击者的技能效果

--forBossFlag打世界boss打在空地上  isFushe:"@1"技能标识
function tankForGuid:beAttacked(delay,type,life,data,kzhz,beAttackerData,isG,posIndex,firetankPos,fireShellPos,forBossFlag,beAttackedPos,isFushe)
    if self.parent and self.parent.isBattleEnd == true then
      do return end
    end
    local posIndexForBoss = nil
    --G_dayin(data)
    local tType = type
    type=GetTidByTankOrder(tType)
    local t_bulletCfg=self.tankBulletCfg[tonumber(tankCfg[type].type)]--self.tankBulletCfg[tType]
    if isG then
        
    end
   
    local bulletframeName
    if self.area==2 then
      if kzhz~=nil then
        bulletframeName="plane2_1.png"
      else
        bulletframeName=t_bulletCfg[1]
      end
    else
      if kzhz~=nil then
          bulletframeName="plane1_1.png"
      else
          if t_bulletCfg[2]==nil then
            bulletframeName=t_bulletCfg[1]
          else
            bulletframeName=t_bulletCfg[2]
          end
      end
    end
    local dataTb=Split(data,"-")
    local leftn=(dataTb[2]==nil and nil or tonumber(dataTb[2]))
         
    local ismiss=false

   local shellNum = 1
   if kzhz==nil and tankCfg[type].type=="1" then
      shellNum = 3
   end

   for i=1,shellNum do
      local beShellSp=CCSprite:createWithSpriteFrameName(bulletframeName)-----bulletframeName "buildingIcon.png"
      if isFushe and isFushe==true then
         delay = 0
         beShellSp:setOpacity(0)
      end
      beShellSp:setAnchorPoint(ccp(0.5,0.5))
      local particleS
      
      if tankCfg[type].type=="2" then
         beShellSp:setScale(0.5)
         particleS= CCParticleSystemQuad:create("boatImage/Wave.plist")
         particleS:setScale(1)
         particleS:setPositionType(kCCPositionTypeFree)
         particleS:setAnchorPoint(ccp(0,0.5))
      end
      

      local aimPos
      local planAimPos=ccp(0,0)
      local bulletStartPos=ccp(0,0)
      local xPL,yPL=40,-60

      if self.area==1 then --右上角的坦克ss
            aimPos=self.rightTopPos[self.pos]
            if self.tankId == 99998 or self.tankId == 99999 then
                local stpos,stPosClone = self:getCanUsePosForBoss(aimPos)
                if tankCfg[type].type=="8" then
                   local  stPosX,stPosY=aimPos.x,aimPos.y
                   local stposfor8 = {ccp(stPosX + 125,stPosY - 30),ccp(stPosX + 45,stPosY - 45),ccp(stPosX-23,stPosY - 5),ccp(stPosX-80,stPosY + 20),ccp(stPosX-155,stPosY + 53),ccp(stPosX-175,stPosY + 133)}
                   local posChangeId = {5,4,3,2,1,6}
                   aimPos=stposfor8[posChangeId[fireShellPos]]
                else
                  if posIndexForBoss == nil then
                      if beAttackedPos ~= nil then
                        local posChangeId = {5,4,3,2,1,6}
                        posIndexForBoss = posChangeId[beAttackedPos]
                      else
                        posIndexForBoss = self:findPosForBoss(type,fireShellPos,stpos,stPosClone)
                      end
                  end
                  aimPos=stpos[posIndexForBoss]
                end
                if aimPos == nil then
                  print("~~~~~~~~~~~~~没有计算出坐标，报错了啦~~~~~~~~~~~~~~")
                  aimPos = self.rightTopPos[2]
                end
                if tankCfg[type].type=="8" then
                  local xr = math.floor(40*math.random())
                  local yr = math.floor(40*math.random())

                  local r = math.random(1,2)
                  if r > 1 then
                     aimPos=ccp(aimPos.x+xr,aimPos.y-yr)
                  else
                     aimPos=ccp(aimPos.x-xr,aimPos.y+yr)
                  end
                end
            end
            if kzhz~=nil then
               bulletStartPos.y=aimPos.y-1000
               bulletStartPos.x=aimPos.x-600
                  
               planAimPos.y=aimPos.y+500
               planAimPos.x=aimPos.x+300
            else
               local  stPosX,stPosY=self.leftDownPos[firetankPos].x,self.leftDownPos[firetankPos].y
               if tankCfg[type].type~="4" then
                   local rotation 
                  rotation=self:getShellRotation(self.leftDownPos[firetankPos],aimPos)
                  beShellSp:setRotation(rotation)
               end
               if tankCfg[type].type~="2" then
                  if tankCfg[type].type=="1" or tankCfg[type].type=="4" or tankCfg[type].sid == "99998" or tankCfg[type].sid == "99999" then
                     stPosX=stPosX+self.leftDownShellStartPos[type][fireShellPos].x
                     stPosY=stPosY+self.leftDownShellStartPos[type][fireShellPos].y
                  else
                     stPosX=stPosX+self.leftDownShellStartPos[type].x
                     stPosY=stPosY+self.leftDownShellStartPos[type].y
                  end
                  
               end
               bulletStartPos.x=stPosX
               bulletStartPos.y=stPosY
            end
            beShellSp:setPosition(bulletStartPos)
            if particleS then
               particleS:setPosition(bulletStartPos.x,bulletStartPos.y)
            end
      else
          aimPos=self.leftDownPos[self.pos]

          if self.tankId == 99998 or self.tankId == 99999 then
              local stpos,stPosClone = self:getCanUsePosForBoss(aimPos)
              if tankCfg[type].type=="8" then
                 local  stPosX,stPosY=aimPos.x,aimPos.y
                 local stposfor8 = {ccp(stPosX + 125,stPosY - 30),ccp(stPosX + 45,stPosY - 45),ccp(stPosX-23,stPosY - 5),ccp(stPosX-80,stPosY + 20),ccp(stPosX-155,stPosY + 53),ccp(stPosX-175,stPosY + 133)}
                 local posChangeId = {5,4,3,2,1,6}
                 aimPos=stposfor8[posChangeId[fireShellPos]]
              else
                if posIndexForBoss == nil then
                    if beAttackedPos ~= nil then
                      local posChangeId = {5,4,3,2,1,6}
                      posIndexForBoss = posChangeId[beAttackedPos]
                    else
                      posIndexForBoss = self:findPosForBoss(type,fireShellPos,stpos,stPosClone)
                    end
                end
                aimPos=stpos[posIndexForBoss]
              end
              if aimPos == nil then
                print("~~~~~~~~~~~~~没有计算出坐标，报错了啦~~~~~~~~~~~~~~")
                aimPos = self.rightTopPos[2]
              end
              if tankCfg[type].type=="8" then
                local xr = math.floor(40*math.random())
                local yr = math.floor(40*math.random())

                local r = math.random(1,2)
                if r > 1 then
                   aimPos=ccp(aimPos.x+xr,aimPos.y-yr)
                else
                   aimPos=ccp(aimPos.x-xr,aimPos.y+yr)
                end
              end
          end
          if kzhz~=nil then
            bulletStartPos.y=aimPos.y+1000
            bulletStartPos.x=aimPos.x+600
             
            -- planAimPos.y=aimPos.y-500
            -- planAimPos.x=aimPos.x-300
            planAimPos.y=aimPos.y - math.random(400,600)
            planAimPos.x=aimPos.x - math.random(200,400)
          else
            local  stPosX,stPosY=self.rightTopPos[firetankPos].x,self.rightTopPos[firetankPos].y
            if tankCfg[type].type~="4" then
                local rotation 
                rotation=self:getShellRotation(self.rightTopPos[firetankPos],aimPos)
                beShellSp:setRotation(rotation)
            end
            if tankCfg[type].type~="2" then 
                if tankCfg[type].type=="1" or tankCfg[type].type=="4" or tankCfg[type].sid == "99998" or tankCfg[type].sid == "99999" then
                    stPosX=stPosX+self.rightTopShellStartPos[type][fireShellPos].x
                    stPosY=stPosY+self.rightTopShellStartPos[type][fireShellPos].y
                else          
                    stPosX=stPosX+self.rightTopShellStartPos[type].x
                    stPosY=stPosY+self.rightTopShellStartPos[type].y
                end
            end
            bulletStartPos.x=stPosX
            bulletStartPos.y=stPosY
          end
          beShellSp:setPosition(bulletStartPos)
          if particleS then
             particleS:setPosition(bulletStartPos.x,bulletStartPos.y)
          end
      end

         
      local function moveEnd()
          if tankCfg[type].type=="4" or tankCfg[type].type=="8" then
          else
            beShellSp:stopAllActions()
            beShellSp:removeFromParentAndCleanup(true)
            beShellSp=nil
          end
          if self.parent and self.parent.isBattleEnd == true then
            do return end
          end
          -- print("~~~~~~~~~~~moveEnd111")
          PlayEffect(audioCfg.tankHit)

          self.sprite:setColor(G_ColorRed)
          if self.tankId == 99998 or self.tankId == 99999 then
             self:setDestroyColor(true)
          end
          local function colorBack( ... )
             self.sprite:setColor(G_ColorWhite)
             if self.tankId == 99998 or self.tankId == 99999 then
                self:setDestroyColor(false)
             end
          end
          local delay = CCDelayTime:create(0.4/self.warSpeed)
          local func = CCCallFunc:create(colorBack)
          local aArr=CCArray:create()
          aArr:addObject(delay)
          aArr:addObject(func)
          local  cfseq=CCSequence:create(aArr)
          self.sprite:runAction(cfseq)

          --播放命中动画
          local beAtEffect=tonumber(tankCfg[type].type)--self.beAttackedEffect[type]
          local mzFrameName
          if beAtEffect == 2 then
            mzFrameName="newHitShip2_"..self.area.."_1.png" --命中动画
          else
            mzFrameName="newHitShip"..beAtEffect.."_1.png" --命中动画
          end
          local mzSp=CCSprite:createWithSpriteFrameName(mzFrameName)
          mzSp:setScale(self.beAttackedEffectScale[beAtEffect])
          local  mzArr=CCArray:create()
          for kk=1,self.beAttackedEffectFrameCount[beAtEffect] do
              local nameStr
              if beAtEffect == 2 then
                nameStr="newHitShip2_"..self.area.."_"..kk..".png"
              else
                nameStr="newHitShip"..beAtEffect.."_"..kk..".png"
              end
              local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
              mzArr:addObject(frame)
          end
          local animation=CCAnimation:createWithSpriteFrames(mzArr)
          animation:setDelayPerUnit(0.08/self.warSpeed)
          local animate=CCAnimate:create(animation)
          if self.tankId == 99998 or self.tankId == 99999 then
             if self.parent and self.parent.bombLayer then
                mzSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--aimPos)
                self.parent.bombLayer:addChild(mzSp,5)
             end
          else
              if beAtEffect == 2 then
                if self.area == 1 then
                  mzSp:setPosition(aimPos.x-10,aimPos.y-10)
                else
                  mzSp:setPosition(aimPos.x+20,aimPos.y+20)
                end
              else
                mzSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--(aimPos.x-5,aimPos.y+5)
              end
              self.parent.bombLayer:addChild(mzSp,5)
          end 
          local function mzEnd()
             mzSp:stopAllActions()
             mzSp:removeFromParentAndCleanup(true)
             mzSp=nil
          end
          local  mzfunc=CCCallFuncN:create(mzEnd)
          local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
          mzSp:runAction(seq)

          if beAtEffect == 8 and ismiss==false then
              local waterTraceSp=CCSprite:createWithSpriteFrameName("newHitWater_1.png")
              local  waterArr=CCArray:create()
              for i=1,21 do
                local nameStr="newHitWater_"..i..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                waterArr:addObject(frame)
              end
              local animation=CCAnimation:createWithSpriteFrames(waterArr)
              animation:setDelayPerUnit(0.08/self.warSpeed)
              local animate=CCAnimate:create(animation)
              if self.parent and self.parent.traceLayer then
                waterTraceSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--aimPos
                self.parent.traceLayer:addChild(waterTraceSp)
              end
              local function mzEnd()
                  waterTraceSp:stopAllActions()
                  waterTraceSp:removeFromParentAndCleanup(true)
                  waterTraceSp=nil
              end
              local  mzfunc=CCCallFuncN:create(mzEnd);
              local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
              waterTraceSp:runAction(seq)
          elseif beAtEffect==2 and ismiss==false then
             local waterTraceSp=CCSprite:createWithSpriteFrameName("newhitWave2_"..self.area.."_1.png")
             local  waterArr=CCArray:create()
             for i=1,17 do
                local nameStr="newhitWave2_"..self.area.."_"..i..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                waterArr:addObject(frame)
             end
             local animation=CCAnimation:createWithSpriteFrames(waterArr)
             animation:setDelayPerUnit(0.08/battleScene.warSpeed)
             local animate=CCAnimate:create(animation)

             local waterSpX,waterSpY
             if self.area == 1 then
              waterSpX = aimPos.x - 10
              waterSpY = aimPos.y - 10
             else
              waterSpX = aimPos.x + 20
              waterSpY = aimPos.y + 20
             end

             if self.parent and self.parent.traceLayer then
                waterTraceSp:setPosition(waterSpX,waterSpY)
                self.parent.traceLayer:addChild(waterTraceSp)
             end
             local function mzEnd()
                  waterTraceSp:stopAllActions()
                  waterTraceSp:removeFromParentAndCleanup(true)
                  waterTraceSp=nil
              end
              local  mzfunc=CCCallFuncN:create(mzEnd);
              local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
              waterTraceSp:runAction(seq)
          end          
      end

      local function shellEnd( ... )
         if tankCfg[type].type=="4" then
         else
            beShellSp:stopAllActions()
            beShellSp:removeFromParentAndCleanup(true)
            beShellSp=nil
         end         
      end

      local parentLayer
      if kzhz==true then
        parentLayer=self.parent.bombLayer
      else
        if tankCfg[type].type=="2" then
          parentLayer=self.parent.bulletLayer
        else
          parentLayer=self.parent.shellLayer
        end
      end
      if parentLayer == nil then
        do return end
      end
      parentLayer:addChild(beShellSp,10)
      beShellSp:setVisible(false)
      if particleS then
         parentLayer:addChild(particleS,5)
         particleS:setVisible(false)
      end

      local function addbeShellSp()
          beShellSp:stopAllActions()
          if self.parent and self.parent.isBattleEnd == true then
            do return end
          end
          beShellSp:setVisible(true)
          if particleS then
             particleS:setVisible(true)
          end
          local shellMV
          local ffunc
          local long=((math.abs(aimPos.y-bulletStartPos.y))^2+(math.abs(aimPos.x-bulletStartPos.x))^2)^(1/2)
          local movetime = 0.3
          if tankCfg[type].type=="2" then
             movetime=1
          end
          if i == shellNum then
             ffunc=CCCallFuncN:create(moveEnd)
             if kzhz==true then
                local arr=CCArray:create()
                for kk=1,12 do
                 local nameStr="plane"..self.area.."_"..kk..".png"
                 local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                 arr:addObject(frame)
                end

                local animation=CCAnimation:createWithSpriteFrames(arr)
                animation:setDelayPerUnit(0.16/self.warSpeed)
                local animate=CCAnimate:create(animation)
                beShellSp:setRotation(-7)

                local moveTo = CCMoveTo:create((kzhz==nil and movetime or 1.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
                local spawn = CCSpawn:createWithTwoActions(moveTo,animate)
                -- beShellSp:runAction(spawn)
                local function removeCallFun( ... )
                  beShellSp:stopAllActions()
                  beShellSp:removeFromParentAndCleanup(true)
                  beShellSp=nil
                end
                local removeFun = CCCallFunc:create(removeCallFun)
                local arr = CCArray:create()
                arr:addObject(spawn)
                arr:addObject(removeFun)
                local seq = CCSequence:create(arr)
                beShellSp:runAction(seq)

                shellMV=CCDelayTime:create((1.2+0.1*fireShellPos)/self.warSpeed)
                
             elseif tankCfg[type].type=="2" then
                local function particleSEnd( ... )
                   particleS:stopAllActions()
                   particleS:removeFromParentAndCleanup(true)
                   particleS=nil
                end
                local particleSMoveto = CCMoveTo:create(movetime/self.warSpeed,aimPos)
                local particleSFunc = CCCallFunc:create(particleSEnd)
                local particleSDelay = CCDelayTime:create(3/self.warSpeed)
                local parr = CCArray:create()
                parr:addObject(particleSMoveto)
                parr:addObject(particleSDelay)
                parr:addObject(particleSFunc)
                local seq = CCSequence:create(parr)
                particleS:runAction(seq)

                shellMV = CCMoveTo:create((kzhz==nil and movetime or 0.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
             elseif tankCfg[type].type=="4" then
                beShellSp:setScaleX(long/232)
                
                local rotation=self:getShellRotation(bulletStartPos,aimPos)
                beShellSp:setRotation(rotation) 
                beShellSp:setAnchorPoint(ccp(0.9,0.5))

                local daodanArr=CCArray:create()
                for kk=1,21 do
                     local nameStr="newDaoDan_"..kk..".png"
                     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                     daodanArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(daodanArr)
                animation:setDelayPerUnit(0.06/self.warSpeed)
                local animate=CCAnimate:create(animation)
                local function removeCallFun( ... )
                   beShellSp:stopAllActions()
                   beShellSp:removeFromParentAndCleanup(true)
                   beShellSp=nil
                end
                local removeFun = CCCallFunc:create(removeCallFun)
                local arr = CCArray:create()
                arr:addObject(animate)
                arr:addObject(removeFun)
                local seq = CCSequence:create(arr)
                beShellSp:runAction(seq)
                if self.area==1 then
                   beShellSp:setFlipY(true)
                end
                shellMV=CCDelayTime:create(0.63/self.warSpeed)
             else
                shellMV=CCMoveTo:create((kzhz==nil and movetime or 1.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
             end
          else
             ffunc=CCCallFuncN:create(shellEnd)
             if tankCfg[type].type=="4" then
             else
                shellMV=CCMoveTo:create(
                  (kzhz==nil and movetime or 1.8)/self.warSpeed,
                  kzhz==nil and ccp(aimPos.x+15*(i-shellNum/2),aimPos.y-20*(i-shellNum/2)) or planAimPos
                )
             end
          end
          local  actionArr=CCArray:create()
          actionArr:addObject(shellMV)
          actionArr:addObject(ffunc)
          local  fseq=CCSequence:create(actionArr)
          beShellSp:runAction(fseq)
      end

      local bedelay=CCDelayTime:create((delay+(i-1)*0.02)/self.warSpeed)
      local func=CCCallFuncN:create(addbeShellSp)
      local aArr=CCArray:create()
      aArr:addObject(bedelay)
      aArr:addObject(func)
      local  cfseq=CCSequence:create(aArr)
      beShellSp:runAction(cfseq) 
   end
   return leftn
end


function tankForGuid:beAttacked2(delay,type,life,data,kzhz,beAttackerData,isG,posIndex,firetankPos,fireShellPos,forBossFlag,beAttackedPos,isFushe)
    if self.parent and self.parent.isBattleEnd == true then
      do return end
    end
    local posIndexForBoss = nil
    --G_dayin(data)
    local tType = type
    type=GetTidByTankOrder(tType)
    local t_bulletCfg=self.tankBulletCfg[tonumber(tankCfg[type].type)]--self.tankBulletCfg[tType]
    if isG then
        
    end
   
    local bulletframeName
    if self.area==2 then
      if kzhz~=nil then
        bulletframeName="plane2_1.png"
      else
        bulletframeName=t_bulletCfg[1]
      end
    else
      if kzhz~=nil then
          bulletframeName="plane1_1.png"
      else
          if t_bulletCfg[2]==nil then
            bulletframeName=t_bulletCfg[1]
          else
            bulletframeName=t_bulletCfg[2]
          end
      end
    end
    local dataTb=Split(data,"-")
    local leftn=(dataTb[2]==nil and nil or tonumber(dataTb[2]))
         
    local ismiss=false
   local shellNum = 1
   if kzhz==nil and tankCfg[type].type=="1" then
      shellNum = 3
   end

   for i=1,shellNum do
      local beShellSp=CCSprite:createWithSpriteFrameName(bulletframeName)-----bulletframeName "buildingIcon.png"
      if isFushe and isFushe==true then
         delay = 0
         beShellSp:setOpacity(0)
      end
      beShellSp:setAnchorPoint(ccp(0.5,0.5))
      local particleS
      
      if tankCfg[type].type=="2" then
         beShellSp:setScale(0.5)
         particleS= CCParticleSystemQuad:create("boatImage/Wave.plist")
         particleS:setScale(1)
         particleS:setPositionType(kCCPositionTypeFree)
         particleS:setAnchorPoint(ccp(0,0.5))
      end
      

      local aimPos
      local planAimPos=ccp(0,0)
      local bulletStartPos=ccp(0,0)
      local xPL,yPL=40,-60

      if self.area==1 then --右上角的坦克ss
            aimPos=self.rightTopPos[self.pos]
            if self.tankId == 99998 or self.tankId == 99999 then
                local stpos,stPosClone = self:getCanUsePosForBoss(aimPos)
                if tankCfg[type].type=="8" then
                   local  stPosX,stPosY=aimPos.x,aimPos.y
                   local stposfor8 = {ccp(stPosX + 125,stPosY - 30),ccp(stPosX + 45,stPosY - 45),ccp(stPosX-23,stPosY - 5),ccp(stPosX-80,stPosY + 20),ccp(stPosX-155,stPosY + 53),ccp(stPosX-175,stPosY + 133)}
                   local posChangeId = {5,4,3,2,1,6}
                   aimPos=stposfor8[posChangeId[fireShellPos]]
                else
                  if posIndexForBoss == nil then
                      if beAttackedPos ~= nil then
                        local posChangeId = {5,4,3,2,1,6}
                        posIndexForBoss = posChangeId[beAttackedPos]
                      else
                        posIndexForBoss = self:findPosForBoss(type,fireShellPos,stpos,stPosClone)
                      end
                  end
                  aimPos=stpos[posIndexForBoss]
                end
                if aimPos == nil then
                  print("~~~~~~~~~~~~~没有计算出坐标，报错了啦~~~~~~~~~~~~~~")
                  aimPos = self.rightTopPos[2]
                end
                if tankCfg[type].type=="8" then
                  local xr = math.floor(40*math.random())
                  local yr = math.floor(40*math.random())

                  local r = math.random(1,2)
                  if r > 1 then
                     aimPos=ccp(aimPos.x+xr,aimPos.y-yr)
                  else
                     aimPos=ccp(aimPos.x-xr,aimPos.y+yr)
                  end
                end
            end
            if kzhz~=nil then
               bulletStartPos.y=aimPos.y-1000
               bulletStartPos.x=aimPos.x-600
                  
               planAimPos.y=aimPos.y+500
               planAimPos.x=aimPos.x+300
            else
               local  stPosX,stPosY=self.leftDownPos[firetankPos].x,self.leftDownPos[firetankPos].y
               if tankCfg[type].type~="4" then
                   local rotation 
                  rotation=self:getShellRotation(self.leftDownPos[firetankPos],aimPos)
                  beShellSp:setRotation(rotation)
               end
               if tankCfg[type].type~="2" then
                  if tankCfg[type].type=="1" or tankCfg[type].type=="4" or tankCfg[type].sid == "99998" or tankCfg[type].sid == "99999" then
                     stPosX=stPosX+self.leftDownShellStartPos[type][fireShellPos].x
                     stPosY=stPosY+self.leftDownShellStartPos[type][fireShellPos].y
                  else
                     stPosX=stPosX+self.leftDownShellStartPos[type].x
                     stPosY=stPosY+self.leftDownShellStartPos[type].y
                  end
                  
               end
               bulletStartPos.x=stPosX
               bulletStartPos.y=stPosY
            end
            beShellSp:setPosition(bulletStartPos)
            if particleS then
               particleS:setPosition(bulletStartPos.x,bulletStartPos.y)
            end
      else
          aimPos=self.leftDownPos[self.pos]

          if self.tankId == 99998 or self.tankId == 99999 then
              local stpos,stPosClone = self:getCanUsePosForBoss(aimPos)
              if tankCfg[type].type=="8" then
                 local  stPosX,stPosY=aimPos.x,aimPos.y
                 local stposfor8 = {ccp(stPosX + 125,stPosY - 30),ccp(stPosX + 45,stPosY - 45),ccp(stPosX-23,stPosY - 5),ccp(stPosX-80,stPosY + 20),ccp(stPosX-155,stPosY + 53),ccp(stPosX-175,stPosY + 133)}
                 local posChangeId = {5,4,3,2,1,6}
                 aimPos=stposfor8[posChangeId[fireShellPos]]
              else
                if posIndexForBoss == nil then
                    if beAttackedPos ~= nil then
                      local posChangeId = {5,4,3,2,1,6}
                      posIndexForBoss = posChangeId[beAttackedPos]
                    else
                      posIndexForBoss = self:findPosForBoss(type,fireShellPos,stpos,stPosClone)
                    end
                end
                aimPos=stpos[posIndexForBoss]
              end
              if aimPos == nil then
                print("~~~~~~~~~~~~~没有计算出坐标，报错了啦~~~~~~~~~~~~~~")
                aimPos = self.rightTopPos[2]
              end
              if tankCfg[type].type=="8" then
                local xr = math.floor(40*math.random())
                local yr = math.floor(40*math.random())

                local r = math.random(1,2)
                if r > 1 then
                   aimPos=ccp(aimPos.x+xr,aimPos.y-yr)
                else
                   aimPos=ccp(aimPos.x-xr,aimPos.y+yr)
                end
              end
          end
          if kzhz~=nil then
            bulletStartPos.y=aimPos.y+1000
            bulletStartPos.x=aimPos.x+600
             
            -- planAimPos.y=aimPos.y-500
            -- planAimPos.x=aimPos.x-300
            planAimPos.y=aimPos.y - math.random(400,600)
            planAimPos.x=aimPos.x - math.random(200,400)
          else
            local  stPosX,stPosY=self.rightTopPos[firetankPos].x,self.rightTopPos[firetankPos].y
            if tankCfg[type].type~="4" then
                local rotation 
                rotation=self:getShellRotation(self.rightTopPos[firetankPos],aimPos)
                beShellSp:setRotation(rotation)
            end
            if tankCfg[type].type~="2" then 
                if tankCfg[type].type=="1" or tankCfg[type].type=="4" or tankCfg[type].sid == "99998" or tankCfg[type].sid == "99999" then
                    stPosX=stPosX+self.rightTopShellStartPos[type][fireShellPos].x
                    stPosY=stPosY+self.rightTopShellStartPos[type][fireShellPos].y
                else          
                    stPosX=stPosX+self.rightTopShellStartPos[type].x
                    stPosY=stPosY+self.rightTopShellStartPos[type].y
                end
            end
            bulletStartPos.x=stPosX
            bulletStartPos.y=stPosY
          end
          beShellSp:setPosition(bulletStartPos)
          if particleS then
             particleS:setPosition(bulletStartPos.x,bulletStartPos.y)
          end
      end

         
      local function moveEnd()
          if tankCfg[type].type=="4" or tankCfg[type].type=="8" then
          else
            beShellSp:stopAllActions()
            beShellSp:removeFromParentAndCleanup(true)
            beShellSp=nil
          end
          if self.parent and self.parent.isBattleEnd == true then
            do return end
          end
          PlayEffect(audioCfg.battle_death)
          self:playDieAnim()

          self.sprite:setColor(G_ColorRed)
          if self.tankId == 99998 or self.tankId == 99999 then
             self:setDestroyColor(true)
          end
          local function colorBack( ... )
             self.sprite:setColor(G_ColorWhite)
             if self.tankId == 99998 or self.tankId == 99999 then
                self:setDestroyColor(false)
             end
          end
          local delay = CCDelayTime:create(0.4/self.warSpeed)
          local func = CCCallFunc:create(colorBack)
          local aArr=CCArray:create()
          aArr:addObject(delay)
          aArr:addObject(func)
          local  cfseq=CCSequence:create(aArr)
          self.sprite:runAction(cfseq)
          
          -- local p = 10
          -- if self.tankId == 99998 or self.tankId == 99999 then
          --     p = 2
          -- end
          -- local posx,posy = self.container:getPosition()
          -- local moveto1 = CCMoveTo:create(0.03/self.warSpeed,ccp(posx-p,posy))
          -- local moveto2 = CCMoveTo:create(0.05/self.warSpeed,ccp(posx+p,posy))
          -- local moveback = CCMoveTo:create(0.03/self.warSpeed,ccp(posx,posy))
          -- local moveArr = CCArray:create()
          -- moveArr:addObject(moveto1)
          -- moveArr:addObject(moveto2)
          -- moveArr:addObject(moveback)
          -- local moveSeq = CCSequence:create(moveArr)
          -- self.container:runAction(moveSeq)
          --播放命中动画
          local beAtEffect=tonumber(tankCfg[type].type)--self.beAttackedEffect[type]
          local mzFrameName
          if beAtEffect == 2 then
            mzFrameName="newHitShip2_"..self.area.."_1.png" --命中动画
          else
            mzFrameName="newHitShip"..beAtEffect.."_1.png" --命中动画
          end
          local mzSp=CCSprite:createWithSpriteFrameName(mzFrameName)
          mzSp:setScale(self.beAttackedEffectScale[beAtEffect])
          local  mzArr=CCArray:create()
          for kk=1,self.beAttackedEffectFrameCount[beAtEffect] do
              local nameStr
              if beAtEffect == 2 then
                nameStr="newHitShip2_"..self.area.."_1.png" --命中动画
              else
                nameStr="newHitShip"..beAtEffect.."_1.png" --命中动画
              end
              local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
              mzArr:addObject(frame)
          end
          local animation=CCAnimation:createWithSpriteFrames(mzArr)
          animation:setDelayPerUnit(0.08/self.warSpeed)
          local animate=CCAnimate:create(animation)
          if self.tankId == 99998 or self.tankId == 99999 then
             if self.parent and self.parent.bombLayer then
                mzSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--aimPos)
                self.parent.bombLayer:addChild(mzSp,5)
             end
          else
              if beAtEffect == 2 then
                if self.area == 1 then
                  mzSp:setPosition(aimPos.x-10,aimPos.y-10)
                else
                  mzSp:setPosition(aimPos.x+20,aimPos.y+20)
                end
              else
                mzSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--(aimPos.x-5,aimPos.y+5)
              end
              self.parent.bombLayer:addChild(mzSp,5)
          end 
          local function mzEnd()
             mzSp:stopAllActions()
             mzSp:removeFromParentAndCleanup(true)
             mzSp=nil
          end
          local  mzfunc=CCCallFuncN:create(mzEnd)
          local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
          mzSp:runAction(seq)

          if beAtEffect == 8 and ismiss==false then
              local waterTraceSp=CCSprite:createWithSpriteFrameName("newHitWater_1.png")
              local  waterArr=CCArray:create()
              for i=1,21 do
                local nameStr="newHitWater_"..i..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                waterArr:addObject(frame)
              end
              local animation=CCAnimation:createWithSpriteFrames(waterArr)
              animation:setDelayPerUnit(0.08/self.warSpeed)
              local animate=CCAnimate:create(animation)
              if self.parent and self.parent.traceLayer then
                waterTraceSp:setPosition(ccp(aimPos.x - 50 + math.random(0,100),aimPos.y - 50 + math.random(0,100)))--aimPos
                self.parent.traceLayer:addChild(waterTraceSp)
              end
              local function mzEnd()
                  waterTraceSp:stopAllActions()
                  waterTraceSp:removeFromParentAndCleanup(true)
                  waterTraceSp=nil
              end
              local  mzfunc=CCCallFuncN:create(mzEnd);
              local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
              waterTraceSp:runAction(seq)
          elseif beAtEffect==2 and ismiss==false then
             local waterTraceSp=CCSprite:createWithSpriteFrameName("newhitWave2_"..self.area.."_1.png")
             local  waterArr=CCArray:create()
             for i=1,17 do
                local nameStr="newhitWave2_"..self.area.."_"..i..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                waterArr:addObject(frame)
             end
             local animation=CCAnimation:createWithSpriteFrames(waterArr)
             animation:setDelayPerUnit(0.08/battleScene.warSpeed)
             local animate=CCAnimate:create(animation)

             local waterSpX,waterSpY
             if self.area == 1 then
              waterSpX = aimPos.x - 10
              waterSpY = aimPos.y - 10
             else
              waterSpX = aimPos.x + 20
              waterSpY = aimPos.y + 20
             end

             if self.parent and self.parent.traceLayer then
                waterTraceSp:setPosition(waterSpX,waterSpY)
                self.parent.traceLayer:addChild(waterTraceSp)
             end
             local function mzEnd()
                  waterTraceSp:stopAllActions()
                  waterTraceSp:removeFromParentAndCleanup(true)
                  waterTraceSp=nil
              end
              local  mzfunc=CCCallFuncN:create(mzEnd);
              local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
              waterTraceSp:runAction(seq)
          end          
      end

      local function shellEnd( ... )
         if tankCfg[type].type=="4" then
         else
            beShellSp:stopAllActions()
            beShellSp:removeFromParentAndCleanup(true)
            beShellSp=nil
         end         
      end

      local parentLayer
      if kzhz==true then
        parentLayer=self.parent.bombLayer
      else
        if tankCfg[type].type=="2" then
          parentLayer=self.parent.bulletLayer
        else
          parentLayer=self.parent.shellLayer
        end
      end
      if parentLayer == nil then
        do return end
      end
      parentLayer:addChild(beShellSp,10)
      beShellSp:setVisible(false)
      if particleS then
         parentLayer:addChild(particleS,5)
         particleS:setVisible(false)
      end

      local function addbeShellSp()
          beShellSp:stopAllActions()
          if self.parent and self.parent.isBattleEnd == true then
            do return end
          end
          beShellSp:setVisible(true)
          if particleS then
             particleS:setVisible(true)
          end
          local shellMV
          local ffunc
          local long=((math.abs(aimPos.y-bulletStartPos.y))^2+(math.abs(aimPos.x-bulletStartPos.x))^2)^(1/2)
          local movetime = 0.3
          if tankCfg[type].type=="2" then
             movetime=1
          end
          if i == shellNum then
             ffunc=CCCallFuncN:create(moveEnd)
             if kzhz==true then
                local arr=CCArray:create()
                for kk=1,12 do
                 local nameStr="plane"..self.area.."_"..kk..".png"
                 local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                 arr:addObject(frame)
                end

                local animation=CCAnimation:createWithSpriteFrames(arr)
                animation:setDelayPerUnit(0.16/self.warSpeed)
                local animate=CCAnimate:create(animation)
                beShellSp:setRotation(-7)

                local moveTo = CCMoveTo:create((kzhz==nil and movetime or 1.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
                local spawn = CCSpawn:createWithTwoActions(moveTo,animate)
                -- beShellSp:runAction(spawn)
                local function removeCallFun( ... )
                  beShellSp:stopAllActions()
                  beShellSp:removeFromParentAndCleanup(true)
                  beShellSp=nil
                end
                local removeFun = CCCallFunc:create(removeCallFun)
                local arr = CCArray:create()
                arr:addObject(spawn)
                arr:addObject(removeFun)
                local seq = CCSequence:create(arr)
                beShellSp:runAction(seq)

                shellMV=CCDelayTime:create((1.2+0.1*fireShellPos)/self.warSpeed)
                
             elseif tankCfg[type].type=="2" then
                local function particleSEnd( ... )
                   particleS:stopAllActions()
                   particleS:removeFromParentAndCleanup(true)
                   particleS=nil
                end
                local particleSMoveto = CCMoveTo:create(movetime/self.warSpeed,aimPos)
                local particleSFunc = CCCallFunc:create(particleSEnd)
                local particleSDelay = CCDelayTime:create(3/self.warSpeed)
                local parr = CCArray:create()
                parr:addObject(particleSMoveto)
                parr:addObject(particleSDelay)
                parr:addObject(particleSFunc)
                local seq = CCSequence:create(parr)
                particleS:runAction(seq)

                shellMV = CCMoveTo:create((kzhz==nil and movetime or 0.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
             elseif tankCfg[type].type=="4" then
                beShellSp:setScaleX(long/232)
                
                local rotation=self:getShellRotation(bulletStartPos,aimPos)
                beShellSp:setRotation(rotation) 
                beShellSp:setAnchorPoint(ccp(0.9,0.5))

                local daodanArr=CCArray:create()
                for kk=1,21 do
                      local nameStr="newDaoDan_"..kk..".png"
                     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                     daodanArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(daodanArr)
                animation:setDelayPerUnit(0.06/self.warSpeed)
                local animate=CCAnimate:create(animation)
                local function removeCallFun( ... )
                   beShellSp:stopAllActions()
                   beShellSp:removeFromParentAndCleanup(true)
                   beShellSp=nil
                end
                local removeFun = CCCallFunc:create(removeCallFun)
                local arr = CCArray:create()
                arr:addObject(animate)
                arr:addObject(removeFun)
                local seq = CCSequence:create(arr)
                beShellSp:runAction(seq)
                if self.area==1 then
                   beShellSp:setFlipY(true)
                end
                shellMV=CCDelayTime:create(0.63/self.warSpeed)
             else
                shellMV=CCMoveTo:create((kzhz==nil and movetime or 1.8)/self.warSpeed,kzhz==nil and aimPos or planAimPos)
             end
          else
             ffunc=CCCallFuncN:create(shellEnd)
             if tankCfg[type].type=="4" then
             else
                shellMV=CCMoveTo:create(
                  (kzhz==nil and movetime or 1.8)/self.warSpeed,
                  kzhz==nil and ccp(aimPos.x+15*(i-shellNum/2),aimPos.y-20*(i-shellNum/2)) or planAimPos
                )
             end
          end
          local  actionArr=CCArray:create()
          actionArr:addObject(shellMV)
          actionArr:addObject(ffunc)
          local  fseq=CCSequence:create(actionArr)
          beShellSp:runAction(fseq)
      end

      local bedelay=CCDelayTime:create((delay+(i-1)*0.02)/self.warSpeed)
      local func=CCCallFuncN:create(addbeShellSp)
      local aArr=CCArray:create()
      aArr:addObject(bedelay)
      aArr:addObject(func)
      local  cfseq=CCSequence:create(aArr)
      beShellSp:runAction(cfseq) 
   end
   return leftn
end


function tankForGuid:getShellRotation(startPos,endPos)
  local rotation
  if self.area==1 then
       local radians = math.atan2(math.abs(endPos.y-startPos.y),(math.abs(endPos.x-startPos.x)))
       local angle = radians * (180/3.1415)
       if startPos.x <endPos.x then
            rotation=(180-angle)
       else
            rotation=(angle)
       end
   else
      local radians = math.atan2(math.abs(endPos.y-startPos.y),(math.abs(endPos.x-startPos.x)))
        local angle = radians * (180/3.1415)
        if startPos.x >endPos.x then
          rotation=((-angle))
        else
          rotation=(-(180-angle))
        end
   end
   return rotation
end

function tankForGuid:playDieAnim() --播放死亡烟雾动画
      local bombPosTb = {
          {{1,ccp(0,0),1},{2,ccp(-1,-11),1.1}},
          {{2,ccp(44,-26),0.85}},
          {{2,ccp(-58,-4),0.85}},
          {{2,ccp(30,-54),0.6}},
          {{2,ccp(-72,28),0.6}},
          {{1,ccp(72,-44),0.45}}
      }
      local num = SizeOfTable(bombPosTb)
      local destoryAc = CCNode:create()--若干爆炸动画
      for k,v in pairs(bombPosTb) do
        for i,j in pairs(v) do
          local frameType = j[1]
          local totalFrames = 22
          if frameType == 2 then
            totalFrames = 27
          end
          local dieSp=CCSprite:createWithSpriteFrameName("newDestory"..frameType.."_1.png")
          local animArr=CCArray:create()
          
          for kk=1,totalFrames do
            local nameStr="newDestory"..frameType.."_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            animArr:addObject(frame)
          end

          local function spCallBack()
            dieSp:stopAllActions()
            dieSp:removeFromParentAndCleanup(true)
          end
          local funcHandler=CCCallFunc:create(spCallBack)

          local animation=CCAnimation:createWithSpriteFrames(animArr)
          animation:setDelayPerUnit(0.08/battleScene.warSpeed)
          local animate=CCAnimate:create(animation)
          local delay=CCDelayTime:create((0.2*(k-1))/battleScene.warSpeed)
          local arr = CCArray:create()
          arr:addObject(delay)
          arr:addObject(animate)
          arr:addObject(funcHandler)
          local seq = CCSequence:create(arr)
          dieSp:runAction(seq)
          dieSp:setAnchorPoint(ccp(0.5,0.5))
          dieSp:setScale(j[3])
          dieSp:setPosition(j[2])
          destoryAc:addChild(dieSp)
        end
      end
      local posX,posY=self.container:getPosition()
      if self.parent then
        destoryAc:setPosition(ccp(posX,posY+40))
        self.parent.bombLayer:addChild(destoryAc,10)
      end

      if self.tankId == 99998 or self.tankId == 99999 then
          do return end
      elseif self.parent then          
          local destoryLayer = CCNode:create()
          destoryLayer:setPosition(posX,posY)
          self.parent.traceLayer:addChild(destoryLayer)
          self.container:setVisible(false)

          self.parent:endBattle(self.area,self.tankId)

          local waveCfg = {
              {ccp(71-65,35-41),1.5,255,0},
              {ccp(47-65,35-45),0.8,200,0},
              {ccp(69-65,35-61),0.5,255,-16},
              {ccp(102-65,35-33),0.7,255,0},
              {ccp(25-65,35-13),1.1,200,0},
              {ccp(107-65,35-58),1.1,200,0},
          }

          local diePic = "newBoatDie.png"
          if tankCfg[self.tankId].type == 2 or tankCfg[self.tankId].type == 4 then
              diePic = "newBoatDie2.png"
          end
          local dieSp = CCSprite:createWithSpriteFrameName(diePic)
          destoryLayer:addChild(dieSp,7)

          --水波
          for k,v in pairs(waveCfg) do
            local mzArr=CCArray:create()
            local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
            for kk=1,10 do
                local nameStr="newBoatDie_wave_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                mzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(mzArr)
            animation:setDelayPerUnit(0.08/self.parent.warSpeed)
            local animate=CCAnimate:create(animation)
            wave1:runAction(CCRepeatForever:create(animate))
            wave1:setPosition(v[1])
            wave1:setScale(v[2])
            wave1:setOpacity(v[3])
            wave1:setRotation(v[4])
            destoryLayer:addChild(wave1)
          end

          local mzArr=CCArray:create()
          local mzSp=CCSprite:createWithSpriteFrameName("newDie_1.png")--命中动画
          for kk=1,14 do
              local nameStr="newDie_"..kk..".png"
              local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
              mzArr:addObject(frame)
          end
          
          local animation=CCAnimation:createWithSpriteFrames(mzArr)
          animation:setDelayPerUnit(0.08/self.parent.warSpeed)
          local animate=CCAnimate:create(animation)

          local repeatForever=CCRepeatForever:create(animate)
          mzSp:runAction(repeatForever)

          mzSp:setPosition(5,51)
          destoryLayer:addChild(mzSp,8)

          local moveTo1 = CCMoveTo:create(1,ccp(posX,posY+5))
          local moveTo2 = CCMoveTo:create(1,ccp(posX,posY))
          local seq = CCSequence:createWithTwoActions(moveTo1,moveTo2)
          destoryLayer:runAction(CCRepeatForever:create(seq))
      end
end


--被火箭攻击
function tankForGuid:beAttackedByRocket(endCallBack)
    local addContainer = self.parent.bombLayer2
    local posx = self.tankPosition.x
    local posy = self.tankPosition.y
    local acArr=CCArray:create()
    local frame

    local rocket = CCSprite:createWithSpriteFrameName("newguid3_p8_daodan.png")
    rocket:setAnchorPoint(ccp(0.5,0))
    rocket:setPosition(ccp(posx,G_VisibleSizeHeight))
    addContainer:addChild(rocket)
    rocket:setScale(2)

    local moveTo2 = CCMoveTo:create(0.5,CCPointMake(posx,posy-300))

    local function playSmoke()
        rocket:stopAllActions()
        rocket:removeFromParentAndCleanup(true)
        rocket = nil
        self:beAttackedByRocket2(endCallBack)
    end
    local nextFun = CCCallFuncN:create(playSmoke)
    local seq = CCSequence:createWithTwoActions(moveTo2,nextFun)
    rocket:runAction(seq)
end

--被火箭攻击之后的爆炸效果
function tankForGuid:beAttackedByRocket2(endCallBack)
    local addContainer = self.parent.bombLayer2
    local posx = self.tankPosition.x
    local posy = self.tankPosition.y
    local function addSpByType(typeStr,max,test)
        local  mzArr=CCArray:create()
        local mzSp=CCSprite:createWithSpriteFrameName(typeStr.."1.png")
        mzSp:setAnchorPoint(ccp(0.5,0.5))
        for kk=1,max do
            local nameStr=typeStr..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            mzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(mzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        local function mzEnd()
           mzSp:stopAllActions()
           mzSp:removeFromParentAndCleanup(true)
           mzSp=nil
        end
        local  mzfunc=CCCallFuncN:create(mzEnd)
        local  seq=CCSequence:createWithTwoActions(animate,mzfunc)
        mzSp:runAction(seq)

        -- local sizeLb = GetTTFLabel(test,20)
        -- sizeLb:setAnchorPoint(ccp(0.5,0.5))
        -- mzSp:addChild(sizeLb)
        -- sizeLb:setColor(G_ColorRed)
        -- sizeLb:setPosition(getCenterPoint(mzSp))

        return mzSp
    end

    local stepIndex = 1
    local function addStep()
        if self.parent == nil or self.parent.bombLayer2 == nil or addContainer == nil then
            do return end
        end
        if stepIndex == 1 then
          local sp = addSpByType("newDestory2_",27,1)
          sp:setPosition(226,1136-934)
          addContainer:addChild(sp,4)
          sp:setScale(3)
        elseif stepIndex == 2 then
          local sp = addSpByType("newHitShip1_",21,2)
          sp:setPosition(226,1136-912)
          addContainer:addChild(sp,5)
          sp:setScale(3)
        elseif stepIndex == 3 then
          local sp1 = addSpByType("newHitShip8_",20,3)--左上角newhit8_
          sp1:setPosition(99,1136-873)
          addContainer:addChild(sp1,1)
          sp1:setScale(1.2)

          local sp2 = addSpByType("newHitShip8_",20,3)--右下角
          sp2:setPosition(358,1136-1079)
          addContainer:addChild(sp2,7)
          sp2:setScale(1.2)
        elseif stepIndex == 4 then
          local sp = addSpByType("newHitShip1_",21,4)
          sp:setPosition(419,1136-1002)
          addContainer:addChild(sp,3)
          sp:setScale(2)
        elseif stepIndex == 5 then
          local sp = addSpByType("newDestory2_",27,5)
          sp:setPosition(54,1136-895)
          addContainer:addChild(sp,2)
          sp:setScale(2)
        elseif stepIndex == 6 then
          local sp = addSpByType("newHitShip1_",21,6)
          sp:setPosition(54,1136-873)
          addContainer:addChild(sp,6)
          sp:setScale(2)
        elseif stepIndex == 7 then
          local sp = addSpByType("newHitShip4_",16,7)
          sp:setPosition(442,1136-1045)
          addContainer:addChild(sp,8)
          sp:setScale(1.2)
        end
        -- PlayEffect(audioCfg.battle_death)
        -- PlayEffect(audioCfg.tankHit)
        PlayEffect("audio/Tank_Dead.mp3")
        stepIndex = stepIndex + 1
    end

    local function endAction()
      self.container:stopAllActions()
      if endCallBack then
        endCallBack()
      end
    end

    local delay = CCDelayTime:create(0.2)
    local delay2 = CCDelayTime:create(0.1)
    local delay3 = CCDelayTime:create(1.5)
    local stepFun = CCCallFuncN:create(addStep)
    local endFun = CCCallFuncN:create(endAction)


    local acArr = CCArray:create()
    acArr:addObject(stepFun)
    acArr:addObject(delay)
    acArr:addObject(stepFun)
    acArr:addObject(delay2)
    acArr:addObject(stepFun)
    acArr:addObject(delay)
    acArr:addObject(stepFun)
    acArr:addObject(delay2)
    acArr:addObject(stepFun)
    acArr:addObject(delay)
    acArr:addObject(stepFun)
    acArr:addObject(delay2)
    acArr:addObject(stepFun)
    acArr:addObject(delay3)
    acArr:addObject(endFun)
    local seq = CCSequence:create(acArr)
    self.container:runAction(seq)
end

function tankForGuid:dispose()
   self.container=nil
   self.sprite=nil --坦克图片
   self.shellSp=nil --子弹
   self.tid=nil
   self.pos=nil
   self.area=nil
   self.leftDownPos=nil
   self.rightTopPos=nil
   self.leftDownShellStartPos=nil
   
   self.leftDownShellEndPos=nil --左方每个坦克的子弹终点值,6个
   self.rightTopShellStartPos=nil --每个坦克子弹相对坦克本身的坐标偏移
   self.firePosNum=nil
   
   self.rightTopShellEndPos=nil --右方每个坦克的子弹终点值,6个   
   self.tankPosition=nil
   self.randMoveDirect=nil
   self.randMove=nil
   self.tickIndex=nil
   self.randPosition=nil
   self.rtankFirePos=nil
   self.ltankFirePos=nil
   self.inBattle=nil
   self.tankBulletCfg=nil
   self=nil
end