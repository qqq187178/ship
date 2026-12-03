xxlSoliderSp={}

function xxlSoliderSp:new(vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.soliderSp=nil
    nc.bkgSp_hp=nil
    nc.proSp_hp=nil
    nc.proLb_hp=nil

    nc.bkgSp_lp=nil
    nc.proSp_lp=nil
    nc.proLb_lp=nil
    return nc
end

function xxlSoliderSp:init(vo)
    local vo=self.vo
    self.isBoomImg=false
    self.buffId=-1
    self.buffTurn=0
    self.buffAttNum=0
    self.isDie=false
    self.isLpEff=false
    xxlExportMag:ins():addShipRes(vo.fid)
    local bkgSp=XXL_getSp(vo.parent, vo.posTb, vo.bkgPic, {anchorCcp=ccp(0,0)})
    self.bkgSp=bkgSp
    
    self.soliderSp=XXL_getSp(bkgSp, XXL_getCenterP(bkgSp, 0, 20), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    self.soliderSp:setScale(vo.cellW/XXL_getW(self.soliderSp))

    local ccpTb=XXL_getCenterP(bkgSp)
    self.skillPosTb=ccp(ccpTb.x, ccpTb.y+15)

    self.bkgSp_hp,self.proSp_hp,self.proLb_hp = G_addPro(bkgSp, ccp(5, 30), "xxl_fs_pro2.png", "xxl_fs_proBkg.png", vo.hp, vo.maxHp, {anchorCcp=ccp(0,0.5)})
    self.bkgSp_lp,self.proSp_lp,self.proLb_lp = G_addPro(bkgSp, ccp(5, 15), "xxl_fs_pro1.png", "xxl_fs_proBkg.png", vo.lp, vo.maxLp, {anchorCcp=ccp(0,0.5)})
    
    if self.vo.lp>=self.vo.maxLp then
        self:lpFull()
    end
    return soliderSp
end

-- 此回合结束
function xxlSoliderSp:hhOver()
    -- 检查技能buff
    if self.buffId>-1 then
        if self.buffId==2 then
            local attVo={colorType=self.vo.colorType, attNum=self.buffAttNum}
            self:beAttEff(attVo)
        end
        print(self.buffId, self.buffTurn, "...........buffid turn")
        self.buffTurn=self.buffTurn-1
        if self.buffTurn<1 and self.buffEff then
            self:cleanBuff()
        end
    end
end

function xxlSoliderSp:cleanBuff()
    self.buffAttNum=0
    self.buffId=-1
    self.buffTurn=0
    if self.buffEff then
        self.buffEff:stopAllActions()
        self.buffEff:removeFromParentAndCleanup(true)
        self.buffEff=nil
    end
end

function xxlSoliderSp:minLp(num)
    self:cleanLpEff()
    self:addLp(-1*num)
end

function xxlSoliderSp:addLp(num)
    if self.isDie==true then
        return
    end
    self.vo.lp=self.vo.lp+num
    self.vo.lp=math.max(0, self.vo.lp)
    self.vo.lp=math.min(self.vo.maxLp, self.vo.lp)
    self.proSp_lp:setScaleX(self.vo.lp/self.vo.maxLp)
    if self.vo.lp>=self.vo.maxLp and self.isDie==false then
        self:lpFull()
    end
end

function xxlSoliderSp:fuHuo()
    self:cleanBuff()
    self.isDie=false
    if self.dieMask then
        self.dieMask:removeFromParentAndCleanup(true)
        self.dieMask=nil
    end
    self:addHp(self.vo.maxHp)
end

function xxlSoliderSp:dieHandler()
    print("isDie...s",self.vo.id)
    self.isDie=true
    self:cleanBuff()
    self:cleanLpEff()
    if self.dieMask==nil then
        self.dieMask=XXL_getScale9Sp(self.bkgSp, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(XXL_getW(self.bkgSp), XXL_getH(self.bkgSp)), {anchorCcp=ccp(0,0), childNum=20, opacity=160})
    end
end

-- 掉血特效
function xxlSoliderSp:beAttEff(attVo, callBack, isSkill)
    local defVo=self.vo
    local attNum,kzState,scaleNum=xxlMonsterVoApi:getBeAttNum(attVo, defVo)
    
    if isSkill then
        print("skill double.........", attNum, attVo.percent)
        attNum=attNum*attVo.percent
    end
    local effTime=0.5
    local fColor=G_ColorWhite
    if scaleNum>1 then
        xxlFightSceneMag:ins():zpEff()
        fColor=G_ColorRed
    elseif scaleNum<1 then
        fColor=ccc3(180,180,180)
    end
    local hitLb=XXL_getLb(defVo.parent, defVo.centerP, "-"..attNum, 35, {anchorCcp=ccp(0.5,0), fColor=fColor, isBold=true})
    local function callFun()
        if hitLb then
            hitLb:removeFromParentAndCleanup(true)
            hitLb=nil
            self:beAtt(attNum)
            if callBack then
                callBack()
            end
        end
    end
    XE_scaleTo(hitLb, scaleNum, effTime, callFun)
    XE_moveTo(hitLb, ccp(defVo.centerP.x, defVo.centerP.y+100), effTime)
    print(self,"....self....id", self.vo.id)
    -- self:boomEff()
end

function xxlSoliderSp:boomEff()
    if self.isBoomImg==true then
        return
    end
    self.isBoomImg=true
    local function callFun()
        self.isBoomImg=false
    end
    local ccpTb=XXL_getCenterP(self.soliderSp)
    self.boomEff=G_addOneEff(self.soliderSp:getParent(), ccp(ccpTb.x-40, ccpTb.y), 14, "xxl_boom_", {anchorCcp=ccp(0.5,0.5), isblend=false, isOne=true, delay=0.07, callBack=callFun})
end

function xxlSoliderSp:beAtt(hp)
    print("solider....beatt...",hp)
    self.vo.hp=self.vo.hp-hp
    self.vo.hp=math.max(0, self.vo.hp)
    self.vo.hp=math.min(self.vo.maxHp, self.vo.hp)
    self.proSp_hp:setScaleX(self.vo.hp/self.vo.maxHp)
    if self.vo.hp<=0 then
        self:dieHandler()
    end
end

function xxlSoliderSp:lpFull()
    if self.isLpEff==true then
        return
    end
    local vo=self.vo
    self.isLpEff=true
    self.bkgEff=G_addOneEff(vo.parent, ccp(vo.posTb.x-10, vo.posTb.y-5), 10, "xxl_skill_", {anchorCcp=ccp(0,0), isblend=false})
end

function xxlSoliderSp:cleanLpEff()
    self.isLpEff=false
    if self.bkgEff then
        self.bkgEff:stopAllActions()
        self.bkgEff:removeFromParentAndCleanup(true)
        self.bkgEff = nil
    end
end

function xxlSoliderSp:clkHandler()
    if self.isDie==true then
        return
    elseif self.buffId==1 or self.buffId==3 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb13"),30)
        return
    end
    if self.vo.lp>=self.vo.maxLp then
        self:minLp(self.vo.lp)
        xxlSoliderMag:ins():playEff(self.vo)
    end
end

function xxlSoliderSp:update()

end

-- 加血特效
function xxlSoliderSp:addAttEff(addNum)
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

function xxlSoliderSp:addHp(addHp)
    self.vo.hp=self.vo.hp+addHp
    self.vo.hp=math.max(0, self.vo.hp)
    self.vo.hp=math.min(self.vo.maxHp, self.vo.hp)
    self.proSp_hp:setScaleX(self.vo.hp/self.vo.maxHp)
end

function xxlSoliderSp:skillHandler(curVo, targetNum, callBack)
    local skillType=curVo.skill
    local skillNum=curVo.para[targetNum] or curVo.para[1]
    local function callFun()
        if callBack then
            callBack()
        end
    end
    if skillType==0 then
        -- 道具回血
        self:skill_addHp(skillNum, true)
    elseif skillType==1 then
        self:cleanBuff()
        -- 1-沉默
        self.buffId=1
        self.buffTurn=curVo.turn
        self.buffEff=G_addOneEff(self.soliderSp:getParent(), self.skillPosTb, 6, "xxl_skill1_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==2 then
        self:cleanBuff()
        -- 2-持续伤害
        self.buffId=2
        self.buffTurn=curVo.turn
        self.buffAttNum=skillNum
        self.buffEff=G_addOneEff(self.soliderSp:getParent(), ccp(self.skillPosTb.x, self.skillPosTb.y+20), 10, "xxl_skill2_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1, scale=0.8})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==3 then
        self:cleanBuff()
        -- 3-眩晕
        self.buffId=3
        self.buffTurn=curVo.turn
        self.buffEff=G_addOneEff(self.soliderSp:getParent(), self.skillPosTb, 10, "xxl_skill3_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==4 then
        self:cleanBuff()
        -- 4-破魔
        local function callBack()
            self:minLp(skillNum)
        end
        G_addOneEff(self.soliderSp:getParent(), self.skillPosTb, 10, "xxl_skill4_", {anchorCcp=ccp(0.5,0.5), isblend=false, delay=0.1, isOne=true, callBack=callBack})
        
        self:beAttEff(curVo, callFun, true)
    elseif skillType==5 then
        -- 5-技能回血
        self:skill_addHp(skillNum)
    end
end

function xxlSoliderSp:skill_addHp(addHp, isItem)
    local function callBack()
    end
    self:addAttEff(addHp)
    G_addOneEff(self.bkgSp, XXL_getCenterP(self.bkgSp), 14, isItem and "xxl_skill_addHp2_" or "xxl_skill_addHp_", {anchorCcp=ccp(0.5,0.5), isOne=true, callBack=callBack})
end

function xxlSoliderSp:def()
    -- body
end

function xxlSoliderSp:dispose()
end
