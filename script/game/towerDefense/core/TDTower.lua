TDTower = {}

function TDTower:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tdsp=nil
    nc.fwSp=nil
    nc.moveIdx=1
    nc.attVoTb={}
    nc.attTime=0
    nc.attLineSp=nil
    nc.attInfo={} --{当前攻击目标， 当前攻击伤害}  光线用的
    nc.curAttMsp=nil --当前在攻击的怪物
    nc.attSoundId=-1 --当前攻击声音
    nc.isDie=false
    nc.soundTime=0--时间间隔，bug，机枪会导致激光等循环音效几秒后失效，用来重新激活
    return nc
end

function TDTower:init(vo)
	self.vo=vo
	self.tdsp=TDTowerVoApi:getSp(vo)
    local tsp=tolua.cast(self.tdsp:getChildByTag(6688),"LuaCCSprite")

    --  塔范围太大了，就不占地方了，同屏就一个不做优化了
    local parentSp=TDMapVoApi:getMapMainNode()
    self.gqSp=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), "td_icon_bkg"..self.vo.lv..".png", {anchorCcp=ccp(0.5,0.5)})
    self.fwSp=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), "td_ty.png", {anchorCcp=ccp(0.5,0.5)})
    self.fwSp:setScale(self.vo.attackRange*2/G_getW(self.fwSp))
    self.fwSp:setVisible(false)

    if self.vo.type==3 then
        self:eff3()
    end
end

function TDTower:eff3()
    local parentSp=TDMapVoApi:getMapMainNode()
    local sdqBkg=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), "td_fire_t3_gq.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
    sdqBkg:setScaleY(0.8)

    local scale=self.vo.attackRange*2/G_getW(sdqBkg)*1.2
    self.sdqSp=G_addSp(sdqBkg, G_getC(sdqBkg), "td_fire_t3_gq.png", {anchorCcp=ccp(0.5,0.5), scale=scale, opacity=120})

    local rotate = CCRotateBy:create(5,360)
    local repeatForever1 = CCRepeatForever:create(rotate)
    self.sdqSp:runAction(repeatForever1)
end

function TDTower:eff3_2()
    local curSpeed=TDMapSceneVoApi:getSpeed()
    local cx=G_getW(self.tdsp)*0.5
    local cy=G_getH(self.tdsp)*0.5
    local posTb={ccp(cx, cy+99.5), ccp(cx, cy+113), ccp(cx-4, cy+119.5), ccp(cx-2, cy+101)}
    local sdEff=G_addOneEff(self.tdsp, posTb[self.vo.cid-8], 10, "td_fire_t3_a3_", {delay=0.05/curSpeed, isOne=true, anchorCcp=ccp(0, 0.5)})
    sdEff:setRotation(math.random(0, 180))
end

function TDTower:dispose(isRemove)
    if self.attSoundId~=-1 then
        TDSoundMag:stopSound(self.attSoundId)
        self.attSoundId=-1
    end

    local mTb=TDMapSceneVoApi:getMspTb()
    -- 删除所有怪物身上的塔标记
    for k,v in pairs(mTb) do
        if v.isDie~=true then
            v["beAtting"..self.vo.tid]=-1 --移除被攻击标识
            v:setMinSpeed(self.vo.tid, 0) --移除减速效果
        end
    end
    if self.gqSp then
        self.gqSp:removeFromParentAndCleanup(true)
        self.gqSp=nil
    end
    self:hidelevelUpEff()
    if self.attLineSp then
        self.attLineSp:removeFromParentAndCleanup(true)
        self.attLineSp=nil
    end
    if self.attLineSp2 then
        self.attLineSp2:removeFromParentAndCleanup(true)
        self.attLineSp2=nil
    end
    if self.sdqSp then
        self.sdqSp:removeFromParentAndCleanup(true)
        self.sdqSp=nil
    end
    
    if self.attEffSp then
        self.attEffSp:removeFromParentAndCleanup(true)
        self.attEffSp=nil
    end

    if self.fwSp then
        self.fwSp:removeFromParentAndCleanup(true)
        self.fwSp=nil
    end
    self.moveIdx=1
    self.attVoTb={}
    self.attTime=0
    self.attInfo={}
    self.curAttMsp=nil

    if isRemove==nil then
        self.tdsp:removeFromParentAndCleanup(true)
        self.tdsp=nil
        self=nil
    end
end

function TDTower:showlevelUpEff()
    if self.lvEffSp==nil then
        local cx=G_getW(self.tdsp)*0.5
        self.lvEffSp=G_addSp(self.tdsp, ccp(cx, 30), "td_lv_arrow.png", {anchorCcp=ccp(0.5,0)})
        local mvTo=CCMoveTo:create(0.35,ccp(cx, 50))
        local mvBack=CCMoveTo:create(0.35,ccp(cx, 30))
        local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
        self.lvEffSp:runAction(CCRepeatForever:create(seq))
    end
end

function TDTower:hidelevelUpEff()
    if self.lvEffSp then
        self.lvEffSp:stopAllActions()
        self.lvEffSp:removeFromParentAndCleanup(true)
        self.lvEffSp=nil
    end
end

function TDTower:levelUp()
    G_addOneEff(self.tdsp, ccp(G_getW(self.tdsp)*0.5, G_getH(self.tdsp)*0.5), 15, "td_tower_lv", {anchorCcp=ccp(0.5,0.5), delay=0.1, chilNum=100, isOne=true})
    self.vo:levelUp()
    tolua.cast(self.tdsp:getChildByTag(66),"CCLabelTTF"):setString(self.vo.lv)
    self.fwSp:setScale(self.vo.attackRange*2/G_getW(self.fwSp))
    self.gqSp:initWithSpriteFrameName("td_icon_bkg"..self.vo.lv..".png")
end

function TDTower:work(dt)
    if self.isDie==true then
        return
    end
    if self.sdqSp then
        self.sdqSp:setRotation(self.sdqSp:getRotation()+0.1)
        self.sdqSp:setScale(self.vo.attackRange*2/G_getW(self.sdqSp)*1.2)
    end

	local mTb=TDMapSceneVoApi:getMspTb()
    self.attTime=self.attTime+dt
    self.soundTime=self.soundTime+dt
    -- 攻击速度 达到攻击间隔
    if self.attTime>self.vo.attackIntervalTime then
        -- 检查所有怪物判断是否进行攻打
        for k,v in pairs(mTb) do
            if v.isDie~=true then
                local mx=v.vo.sx
                local my=v.vo.sy
                local tdx=self.vo.sx
                local tdy=self.vo.sy
                local isIns=G_inOval(mx,my,tdx,tdy,self.vo.attackRange,self.vo.attackRange*0.8)
                if isIns==true then
                    -- print("到攻击范围了...", k, v.vo.id)
                    self:checkAtt(v)
                else
                    v["beAtting"..self.vo.tid]=-1 --移除被攻击标识
                    v:setMinSpeed(self.vo.tid, 0) --移除减速效果
                    v:removeBeAttEff2()
                end
            end
        end
    end

    -- 删除挂掉的
    for k,v in pairs(self.attVoTb) do
        if v.isDie==true or v["beAtting"..self.vo.tid]==-1 then
            v:removeBeAttEff2()
            table.remove(self.attVoTb, k, 1)
        end
    end

    -- 如果没有攻击目标了，隐藏激光
    if #self.attVoTb<1 then 
        if self.attLineSp then
            self.attLineSp:setVisible(false)
            self.attLineSp2:setVisible(false)
        elseif self.attEffSp then
            self.attEffSp:stopAllActions()
            self.attEffSp:removeFromParentAndCleanup(true)
            self.attEffSp=nil
        end
        if self.attSoundId~=-1 then
            TDSoundMag:stopSound(self.attSoundId)
            self.attSoundId=-1
        end
    end

    -- 下一次攻击重新计算时间
    if self.attTime>self.vo.attackIntervalTime then
        if self.vo.type==3 then
            self:eff3_2()
        end
        self.attTime=self.attTime%self.vo.attackIntervalTime
    end

    self:lineFollow()
    if self.vo.type==2 then
        self:zdEff()
    end
end

-- 炮头跟随怪物
function TDTower:followMonster()
    if self.curAttMsp and self.curAttMsp.vo and self.curAttMsp["beAtting"..self.vo.tid] and self.curAttMsp["beAtting"..self.vo.tid]~=-1 then
        local mSp=self.curAttMsp
        local targetX=mSp.vo.sx
        local targetY=mSp.vo.sy
        local curX=self.vo.sx
        local curY=self.vo.sy
        
        local x1,y1,x2,y2=curX,curY,targetX,targetY
        local r=math.atan2(y2-y1,x2-x1)*180/math.pi

        r=r==0 and 0 or math.floor(-1*r)
        if r<0 then
            r=360+r
        end
        
        TDTowerVoApi:rotationSp(self.vo, self.tdsp, r)
    end
end

-- 攻击个数未满
function TDTower:checkAtt(mSp)
    if mSp["beAtting"..self.vo.tid] and mSp["beAtting"..self.vo.tid]~=-1 then
        self:att(mSp)
    elseif #self.attVoTb<self.vo.attackNums or self.vo.attackNums==0 then
        -- 还有空余攻击位
        mSp["beAtting"..self.vo.tid]=#self.attVoTb+1
        table.insert(self.attVoTb, mSp)
        self:att(mSp)
    end
end

-- 激光攻击特效需要一直跟随，如果按攻击间隔看着会卡
function TDTower:lineFollow()
    if self.attInfo[1] and self.attInfo[1].vo and self.attInfo[1]["beAtting"..self.vo.tid] and self.attInfo[1]["beAtting"..self.vo.tid]~=-1 then
        local mSp=self.attInfo[1]
        local targetX=mSp.vo.sx
        local targetY=mSp.vo.sy
        local curX=self.vo.sx+10
        local curY=self.vo.sy+G_getH(self.tdsp)+self:getLineY()
        
        local x1,y1,x2,y2=curX,curY,targetX,targetY
        local r=math.atan2(y2-y1,x2-x1)*180/math.pi
        local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))+60

        r=r==0 and 0 or math.floor(-1*r)
        if r<0 then
            r=360+r
        end
        self.attLineSp:setVisible(true)
        self.attLineSp2:setVisible(true)
        self.attLineSp2:setPosition(targetX, targetY)
        self.attLineSp:setScaleX(disNum/G_getW(self.attLineSp)*2)
        self.attLineSp:setRotation(r)

        self:checkAttLineSpParent(r)
    end
end

function TDTower:zdEff()
    if #self.attVoTb>0 then
        local rndx = math.random(-2,2)
        local rndy = math.random(-2,2)
        local tsp=tolua.cast(self.tdsp:getChildByTag(6688),"LuaCCSprite")
        tsp:setPosition(ccp(G_getW(self.tdsp)*0.5+rndx,G_getH(self.tdsp)*0.5+rndy))
    end
end

-- 1=范围溅射，2=单体攻击，3=范围减速 4=单体持续伤害
function TDTower:att(mSp)
    self.curAttMsp=mSp
    self:followMonster()
    if self.vo.type==1 then
        self:att1(mSp)
    elseif self.vo.type==2 then
        if self.soundTime>0.07 then
            self.soundTime=0
            if self.attSoundId~=-1 then
                SimpleAudioEngine:sharedEngine():stopEffect(self.attSoundId)
            end
            self.attSoundId=TDSoundMag:playSound(4)
        end
        self:att2(mSp)
    elseif self.vo.type==3 then
        if self.attSoundId~=-1 and self.soundTime>3 then
            self.soundTime=0
            SimpleAudioEngine:sharedEngine():stopEffect(self.attSoundId)
            self.attSoundId=-1
        end
        if self.attSoundId==-1 then
            self.attSoundId=TDSoundMag:playSound(8)
        end
        self:att3(mSp)
    elseif self.vo.type==4 then
        if self.attSoundId~=-1 and self.soundTime>1 then
            self.soundTime=0
            SimpleAudioEngine:sharedEngine():stopEffect(self.attSoundId)
            self.attSoundId=-1
        end
        if self.attSoundId==-1 then
            self.attSoundId=TDSoundMag:playSound(3)
        end
        if self.attLineSp==nil then
            self:att4(mSp)
            self.attInfo={mSp, self.vo.dmg[1]}
        else 
            if self.attInfo[1].vo and self.attInfo[1]==mSp then
                self.attInfo[2]=math.min(self.attInfo[2]+self.vo.dmg[2], self.vo.dmg[3])
            else
                self.attInfo={mSp, self.vo.dmg[1]}
            end
            self:lineFollow()
        end
        -- self.attLineSp:setScaleY(self.attInfo[2]/self.vo.dmg[1])
        mSp:beAtt(self.attInfo[2])
    end
end

-- 炮塔溅射伤害，炮弹飞过去炸开
function TDTower:att1(mSp)
    TDSoundMag:playSound(2)
    local curSpeed=TDMapSceneVoApi:getSpeed()
    if self.attEffSp then
        self.attEffSp:removeFromParentAndCleanup(true)
        self.attEffSp=nil
    end

    self.attEffSp=G_addSp(self.tdsp, ccp(0,0), "td_fire_t1_a1_1.png", {anchorCcp=ccp(0,0), opacity=0})
    self.attEffSp:setScaleY(0.8)

    local sr=45
    local rTb={0, sr*1, sr*2, sr*3, sr*4, sr*5, sr*6, sr*7}
    local rNum=rTb[self.vo.rid+1]

    local sx=mSp.vo.sx
    local sy=mSp.vo.sy

    local effSp1=G_addOneEff(self.attEffSp, self.vo:getFirePos(1), 10, "td_fire_t1_a1_", {delay=0.03/curSpeed, chilNum=3, isOne=true, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    effSp1:setRotation(rNum)

    local function callFun1( ... )
        local effSp1=G_addOneEff(self.attEffSp, self.vo:getFirePos(2), 10, "td_fire_t1_a1_", {delay=0.03/curSpeed, chilNum=2, isOne=true, isblend=false, anchorCcp=ccp(0.5, 0.5)})
        effSp1:setRotation(rNum)
    end
    E_dealyFun(self.attEffSp, 0.1/curSpeed, callFun1)

    local function callFun2( ... )
        local effSp1=G_addOneEff(self.attEffSp, self.vo:getFirePos(3), 10, "td_fire_t1_a1_", {delay=0.03/curSpeed, chilNum=1, isOne=true, isblend=false, anchorCcp=ccp(0.5, 0.5)})
        effSp1:setRotation(rNum)
    end
    E_dealyFun(self.attEffSp, 0.2/curSpeed, callFun2)

    local function callfun4()
        if mSp and mSp.vo then
            if self.attEffSp then
                self.attEffSp:removeFromParentAndCleanup(true)
                self.attEffSp=nil

                TDTowerVoApi:attEff1(self.vo, sx, sy)
            end
        end
    end
    E_dealyFun(self.attEffSp, 0.5/curSpeed, callfun4)
end

-- 普通单体攻击
function TDTower:att2(mSp)
    local sr=45
    local rTb={0, sr*1, sr*2, sr*3, sr*4, sr*5, sr*6, sr*7}
    local rNum=rTb[self.vo.rid+1]

    if self.attEffSp==nil then
        local curSpeed=TDMapSceneVoApi:getSpeed()
        
        self.attEffSp=G_addSp(self.tdsp, ccp(0,0), "td_fire_t2_a1_1.png", {anchorCcp=ccp(0,0), opacity=0})
        self.attEffSp:setScaleY(0.8)

        self.attEff_type2=G_addOneEff(self.attEffSp, self.vo:getFirePos2(1), 12, "td_fire_t2_a1_", {delay=0.07/curSpeed, chilNum=3, anchorCcp=ccp(0.5, 0.5)})
        self.attEff_type2:setRotation(rNum)
    end
    if mSp and mSp.vo then
        mSp:beAtt2(self.vo.dmg)
    end

    self.attEff_type2:setPosition(self.vo:getFirePos2(1))
    self.attEff_type2:setRotation(rNum)

end

function TDTower:addSelf()
    self.tdsp:setScale(0)
    self.tdsp:setAnchorPoint(ccp(0.5, 0))
    local sy=G_getPy(self.tdsp)-G_getH(self.tdsp)*0.5
    if self.vo.type==1 then
        sy=sy-15
    elseif self.vo.type==2 then
        sy=sy-5
    elseif self.vo.type==3 then
        sy=sy-25
    elseif self.vo.type==4 then
        sy=sy-35
    end
    self.tdsp:setPosition(G_getPx(self.tdsp), sy)
    E_scaleTo(self.tdsp, 1, 0.13)
    local parentSp=TDMapVoApi:getMapMainNode()
    G_addOneEff(parentSp, ccp(self.vo.sx, self.vo.sy), 14, "td_tower_xs_eff", {delay=0.05, isOne=true, anchorCcp=ccp(0.5, 0.5)})
end

function TDTower:removeSelf()
    self.isDie=true
    local function callFun()
        TDMapSceneVoApi:deleteTdsp(self.vo.tid)
    end

    self:dispose(true)
    self.tdsp:setAnchorPoint(ccp(0.5, 0))
    self.tdsp:setPosition(G_getPx(self.tdsp), G_getPy(self.tdsp)-G_getH(self.tdsp)*0.5)
    E_scaleTo(self.tdsp, 0, 0.13, callFun)
    local parentSp=TDMapVoApi:getMapMainNode()
    G_addOneEff(parentSp, ccp(self.vo.sx, self.vo.sy), 14, "td_tower_xs_eff", {delay=0.05, isOne=true, anchorCcp=ccp(0.5, 0.5)})
end

-- 群体伤害，直接掉血，减速
function TDTower:att3(mSp)
    mSp:setMinSpeed(self.vo.tid, self.vo.eValue)
    mSp:beAtt(self.vo.dmg)
end

function TDTower:getLineY()
    if self.vo.cid==13 then
        return -95
    elseif self.vo.cid==14 then
        return -100
    elseif self.vo.cid==15 or self.vo.cid==16 then
        return -110
    end
    return -75
end

function TDTower:att4(mSp)
    local targetX=mSp.vo.sx
    local targetY=mSp.vo.sy
    local curX=self.vo.sx+10
    local curY=self.vo.sy+G_getH(self.tdsp)+self:getLineY()
    
    local x1,y1,x2,y2=curX,curY,targetX,targetY
    local r=math.atan2(y2-y1,x2-x1)*180/math.pi
    local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))

    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local parentSp=TDMapVoApi:getMapTowerNode()
    local curSpeed=TDMapSceneVoApi:getSpeed()
    -- self.attLineSp=G_addSp(parentSp, ccp(self.vo.sx+10, self.vo.sy+G_getH(self.tdsp)-75), "td_fire_t4_a2_1.png", {anchorCcp=ccp(0.5,0.5), chilNum=2})
    self.attLineSp=G_addOneEff(parentSp, ccp(self.vo.sx+10, self.vo.sy+G_getH(self.tdsp)+self:getLineY()), 8, "td_fire_t4_a2_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5,0.5), chilNum=300, isOne=false, isblend=false})
    self.attLineSp:setScaleX(disNum/G_getW(self.attLineSp)*2)
    -- self.attLineSp:setScaleY(0.1)
    self.attLineSp:setRotation(r)

    self.attLineSp2=G_addOneEff(parentSp, ccp(targetX, targetY), 8, "td_fire_t4_a3_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5,0.5), chilNum=99999, isOne=false, isblend=false})

    self:checkAttLineSpParent(r)
end

function TDTower:checkAttLineSpParent(r)
    local parentSp=TDMapVoApi:getMapTowerNode()
    if r>180 then
        parentSp:reorderChild(self.tdsp, 9999)
        parentSp:reorderChild(self.attLineSp, 1)
    else
        parentSp:reorderChild(self.tdsp, 1)
        parentSp:reorderChild(self.attLineSp, 9999)
    end
    parentSp:reorderChild(self.attLineSp2, 99999)
end

