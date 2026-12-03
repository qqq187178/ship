xxlMonsterSp={}

function xxlMonsterSp:new(vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.monsterSp=nil
    nc.bkgSp_hp=nil
    nc.proSp_hp=nil
    nc.proLb_hp=nil

    nc.bkgSp_lp=nil
    nc.proSp_lp=nil
    nc.proLb_lp=nil

    print("aaaaa1.......", vo.id)
    return nc
end

function xxlMonsterSp:init(vo)
    local vo=self.vo
    self.isBoomImg=false
    self.buffId=-1
    self.buffTurn=0
    xxlExportMag:ins():addShipRes(vo.fid)
    
    local bkgSp=XXL_getSp(vo.parent, vo.posTb, vo.bkgPic, {anchorCcp=ccp(0,0), opacity=0})
    self.bkgEff=G_addOneEff(bkgSp, XXL_getCenterP(bkgSp), 12, "xxl_quan"..vo.colorType.."_", {anchorCcp=ccp(0.5,0.3), isblend=false})
    self.bkgSp=bkgSp
    self.monsterSp=XXL_getSp(bkgSp, XXL_getCenterP(bkgSp, 0, 20), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    self.monsterSp:setScale(vo.cellW/XXL_getW(self.monsterSp)+0.2)
    local ccpTb=XXL_getCenterP(self.monsterSp)
    self.skillPosTb=ccp(ccpTb.x-20, ccpTb.y+15)

    self.bkgSp_hp,self.proSp_hp,self.proLb_hp = G_addPro(bkgSp, ccp(5, 30), "xxl_fs_pro4.png", "xxl_fs_pro3.png", vo.hp, vo.maxHp, {anchorCcp=ccp(0,0)})
    self.bkgSp_lp,self.proSp_lp,self.proLb_lp = G_addPro(bkgSp, ccp(5, 25), "xxl_fs_pro5.png", "xxl_fs_pro3.png", vo.lp, vo.maxLp, {anchorCcp=ccp(0,0)})

    self.hhNum=vo.atkCD
    
    self.hhSp=XXL_getSp(bkgSp, ccp(115,32), "xxl_fs_mn.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
    local lbBkg=XXL_getSp(bkgSp, ccp(100,28), "xxl_fs_mnbkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
    self.hhLb=XXL_getLb(lbBkg, XXL_getCenterP(lbBkg), self.hhNum, 22, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self:checkHuoEff()

    return monsterSp
end

function xxlMonsterSp:checkHuoEff()
    if self.hhNum==1 and self.hhEff==nil then
        self.hhEff=G_addOneEff(self.bkgSp, ccp(115,32), 13, "xxl_huo_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1, childNum=1})
        self.hhSp2=XXL_getSp(self.bkgSp, ccp(115,32), "xxl_fs_mn2.png", {anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0})

        -- 循环，红色导弹盖在导弹上面，透明度变化：时间：0-0.6-1.2s，透明度：100%-0-100%
        local fade1=CCFadeTo:create(0.6,255)
        local fade2=CCFadeTo:create(0.6,0)
        local fade3=CCFadeTo:create(0.6,255)
        local acArr=CCArray:create()
        acArr:addObject(fade1)
        acArr:addObject(fade2)
        acArr:addObject(fade3)
        local seq=CCSequence:create(acArr)
        self.hhSp2:runAction(CCRepeatForever:create(seq))
    else
        self:removeHuoEff()
    end
end

function xxlMonsterSp:resetData(hNum)
    self.hhNum=hNum
    self.hhLb:setString(self.hhNum)
end

function xxlMonsterSp:removeHuoEff()
    if self.hhEff then
        self.hhEff:stopAllActions()
        self.hhEff:removeFromParentAndCleanup(true)
        self.hhEff=nil
    end
    if self.hhSp2 then
        self.hhSp2:stopAllActions()
        self.hhSp2:removeFromParentAndCleanup(true)
        self.hhSp2=nil
    end
end

-- 此回合结束
function xxlMonsterSp:hhOver()
    if self.vo.hp==0 then
        eventDispatcher:dispatchEvent("xxlMonsterAttEvet")
        do return end
    end
    local vo=self.vo
    self.hhNum=self.hhNum-1
    if self.hhNum<1 then
        self.hhNum=vo.atkCD
    end
    self.hhLb:setString(self.hhNum)
    self:checkHuoEff()

    -- 检查技能buff
    if self.buffId>-1 then
        if self.buffId==2 then
            local attVo={colorType=self.vo.colorType, attNum=self.buffAttNum}
            local function callxx()
                if self.vo.hp<=0 then
                    eventDispatcher:dispatchEvent("xxlAttEvet")
                end
            end
            self:beAttEff(attVo, callxx)
        end

        print(self.buffTurn, "......xxxx")
        self.buffTurn=self.buffTurn-1
        if self.buffTurn<1 and self.buffEff then
            self:cleanBuff()
        end
    end

    -- 攻击要在技能检查后，可能会扣蓝
    if self.hhNum==vo.atkCD and self.buffId~=3 then
        self:att()
    else
        eventDispatcher:dispatchEvent("xxlMonsterAttEvet")
    end

    self:addLp()
end

function xxlMonsterSp:minLp(num)
    if self.vo.hp<=0 then
        return
    end
    self:addLp(-1*num)
end

function xxlMonsterSp:addLp(num)
    if self.vo.hp<=0 then
        return
    end
    print("add......",num, self.proSp_lp)
    local addLp=num or self.vo.addLp
    self.vo.lp=self.vo.lp+addLp
    self.vo.lp=math.max(0, self.vo.lp)
    self.vo.lp=math.min(self.vo.maxLp, self.vo.lp)
    self.proSp_lp:setScaleX(self.vo.lp/self.vo.maxLp)
end

function xxlMonsterSp:att()
    local vo=self.vo

    local function callFun()
        eventDispatcher:dispatchEvent("xxlMonsterAttEvet")
        if vo.lp>=vo.maxLp and self.buffId~=1 and self.buffId~=3 then
            
           self:minLp(self.vo.lp)
           xxlMonsterMag:ins():playEff(self.vo)
        end
    end

    -- 随机找到一个士兵攻击
    local len,idxTb=xxlSoliderMag:ins():getStbLen(true)
    local defIdx=idxTb[math.random(1, len)]
    local defCell=xxlSoliderMag:ins():getSTb()[defIdx]

    local function callFun2()
        defCell:beAttEff(self.vo, callFun)
    end

    xxlSoliderEff:ins():fsEff(self.vo, defCell.vo, true, callFun2)
end

function xxlMonsterSp:beAttEff(attVo, callBack, isSkill)
    local defVo=self.vo
    local attNum,kzState,scaleNum=xxlMonsterVoApi:getBeAttNum(attVo, defVo)    -- end
    if isSkill then
        print("skill double.........", attNum, attVo.percent)
        attNum=attNum*attVo.percent
    end
    local effTime=0.5
    local fColor=G_ColorWhite
    if scaleNum>1 then
        fColor=G_ColorRed
        xxlFightSceneMag:ins():zpEff()
    elseif scaleNum<1 then
        fColor=ccc3(180,180,180)
    end
    print("...a.a..a..", callBack, isSkill)
    local hitLb=XXL_getLb(defVo.parent, ccp(defVo.sx+30, defVo.sy), "-"..attNum, 35, {anchorCcp=ccp(0.5,0), fColor=fColor, isBold=true})
    local function callFun()
        if hitLb then
            hitLb:removeFromParentAndCleanup(true)
            hitLb=nil
            self:beAtt(attNum, callBack)
        end
    end
    XE_scaleTo(hitLb, scaleNum, effTime, callFun)
    XE_moveTo(hitLb, ccp(defVo.sx+30, defVo.sy+100), effTime) 
    self:boomEff()
end

function xxlMonsterSp:beAtt(hp, callBack)
    if self.vo.hp<=0 then
        if callBack then
            callBack()
        end
        return
    end

    self.vo.hp=self.vo.hp-hp
    self.vo.hp=math.max(0, self.vo.hp)
    self.vo.hp=math.min(self.vo.maxHp, self.vo.hp)
    self.proSp_hp:setScaleX(self.vo.hp/self.vo.maxHp)

    if self.vo.hp==0 then
        self:setDie(callBack)
    else
        if callBack then
            callBack()
        end
    end
end

function xxlMonsterSp:cleanBuff()
    self.buffAttNum=0
    self.buffId=-1
    self.buffTurn=0
    if self.buffEff then
        self.buffEff:stopAllActions()
        self.buffEff:removeFromParentAndCleanup(true)
        self.buffEff=nil
    end
end

-- 加血特效
function xxlMonsterSp:addAttEff(addNum)
    local effTime=0.5
    local defVo=self.vo
    local hitLb=XXL_getLb(defVo.parent, defVo.centerP, "+"..addNum, 35, {anchorCcp=ccp(0.5,0), fColor=G_ColorGreenTask, isBold=true})
    local function callFun()
        if hitLb then
            hitLb:removeFromParentAndCleanup(true)
            hitLb=nil
            self:addHp(addNum)
        end
    end
    XE_scaleTo(hitLb, 1, effTime, callFun)
    XE_moveTo(hitLb, ccp(defVo.centerP.x, defVo.centerP.y+100), effTime)
end

function xxlMonsterSp:skillHandler(curVo, targetNum, callBack)
    local skillType=curVo.skill
    local skillNum=curVo.para[targetNum]
    print("curVo.turn....", curVo.turn)
    local function callFun()
        if callBack then
            callBack()
        end
    end
    if skillType==1 then
        self:cleanBuff()
        -- 1-沉默
        self.buffId=1
        self.buffTurn=curVo.turn
        self.buffEff=G_addOneEff(self.monsterSp:getParent(), self.skillPosTb, 6, "xxl_skill1_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==2 then
        self:cleanBuff()
        -- 2-持续伤害
        self.buffId=2
        self.buffAttNum=skillNum
        self.buffTurn=curVo.turn
        self.buffEff=G_addOneEff(self.monsterSp:getParent(), ccp(self.skillPosTb.x, self.skillPosTb.y-20), 10, "xxl_skill2_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1, scale=0.8})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==3 then
        self:cleanBuff()
        -- 3-眩晕
        self.buffId=3
        self.buffTurn=curVo.turn
        self.buffEff=G_addOneEff(self.monsterSp:getParent(), self.skillPosTb, 10, "xxl_skill3_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==4 then
        -- 4-破魔
        local function callBack()
            print("......ssfdsafsdfsd")
            self:minLp(skillNum)
        end
        G_addOneEff(self.monsterSp:getParent(), self.skillPosTb, 10, "xxl_skill4_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1, isOne=true, callBack=callBack})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==5 then
        -- 5-技能回血
        self:skill_addHp(skillNum)
    else
        print("monsterSp....error.....notFindSkill...", skillType)
    end
end

function xxlMonsterSp:skill_addHp(addHp, isItem)
    local function callBack()
        
    end
    self:addAttEff(addHp)
    G_addOneEff(self.bkgSp, XXL_getCenterP(self.bkgSp), 14, isItem and "xxl_skill_addHp2_" or "xxl_skill_addHp_", {anchorCcp=ccp(0.5,0.5), isOne=true, callBack=callBack})
end

function xxlMonsterSp:addHp(addHp)
    self.vo.hp=self.vo.hp+addHp
    self.vo.hp=math.max(0, self.vo.hp)
    self.vo.hp=math.min(self.vo.maxHp, self.vo.hp)
    self.proSp_hp:setScaleX(self.vo.hp/self.vo.maxHp)
end

function xxlMonsterSp:boomEff()
    if self.isBoomImg==true then
        return
    end
    self.isBoomImg=true
    local function callFun()
        self.isBoomImg=false
    end
    local ccpTb=XXL_getCenterP(self.monsterSp)
    G_addOneEff(self.monsterSp:getParent(), ccp(ccpTb.x-40, ccpTb.y), 14, "xxl_boom_", {anchorCcp=ccp(0.5,0.5), isblend=false, isOne=true, delay=0.07, callBack=callFun})
end

function xxlMonsterSp:setDie(callBack)
    if self.bkgSp_hp then
        self.bkgSp_hp:removeFromParentAndCleanup(true)
        self.bkgSp_hp=nil
    end
    if self.bkgSp_lp then
        self.bkgSp_lp:removeFromParentAndCleanup(true)
        self.bkgSp_lp=nil
    end
    if self.bkgEff then
        self.bkgEff:stopAllActions()
        self.bkgEff:removeFromParentAndCleanup(true)
        self.bkgEff=nil
    end
    
    local function callFun()
        -- 怪物死亡掉落奖励
        -- local posTb=XXL_getCenterP(self.bkgSp, self.vo.posTb.x, self.vo.posTb.y)
        -- self.rewardSp=XXL_getSp(self.vo.parent, posTb, "greenBg.png", {anchorCcp=ccp(0.5,0.5), scale=0.5})
        
        XXL_setP(self.bkgSp, ccp(9999,999))
        if callBack then
            callBack()
        end
    end
    local ccpTb=XXL_getCenterP(self.monsterSp)
    G_addOneEff(self.monsterSp:getParent(), ccp(ccpTb.x-40, ccpTb.y), 25, "xxl_die_npc_", {anchorCcp=ccp(0.5,0.5), isblend=false, isOne=true, delay=0.07, callBack=callFun})
end

function xxlMonsterSp:dispose()
    -- if self.rewardSp then
    --     self.rewardSp:removeFromParentAndCleanup(true)
    --     self.rewardSp=nil
    -- end
    print("aaaaa2.......", self.vo.id)
    self:removeHuoEff()
    self.bkgSp:removeAllChildrenWithCleanup(true)
    self.bkgSp:removeFromParentAndCleanup(true)
    self.bkgSp=nil
    self.vo=nil
end
