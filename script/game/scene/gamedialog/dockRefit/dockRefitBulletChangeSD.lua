
-- 船坞改造厂 武器更换炮弹小界面
dockRefitBulletChangeSD=newSmallDialog:new()

function dockRefitBulletChangeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = false

    return nc
end

function dockRefitBulletChangeSD:dispose()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.info.refresh",{})
    end
    G_rj(self.jpgPath)
end

function dockRefitBulletChangeSD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
    if params.bulletIdx then
        self.bulletIdx = params.bulletIdx
    end
    if params.showType then
        self.showType = params.showType
    end
end

function dockRefitBulletChangeSD:initContent()

    self.selectLayer = CCLayer:create()
    self.selectLayer:setContentSize(CCSizeMake(self.conW, self.conH))
    self.selectLayer:setPosition(ccp(0, 0))
    self.contentBg:addChild(self.selectLayer)

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local wData = dockRefitVoApi:getWeaponList(self.wKey)

    self.jpgPath = "public/dockRefit/dockRefit_changeBulletBg"..self.bulletIdx..".jpg"
    G_addSp_noPlist(self.selectLayer, self.jpgPath, ccp(self.conW/2,self.conH), {anchorCcp=ccp(0.5,1), childNum=0})
    
    local bulletList = cfg.advancedSkill[self.bulletIdx]
    local curBulletKey = self.showType == 1 and bulletList[1] or dockRefitVoApi:getGunSkillList(wData)[self.bulletIdx]
    local curBulletId = self.showType == 1 and dockRefitVoApi:getBulletCfg(curBulletKey)["bullet"] or dockRefitVoApi:getWeaponBulletId(wData,self.bulletIdx)
    local selectIdx = 0
    local curSelect = nil

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function setCheckFunc(idx,flag)
            local sp = tolua.cast(self.selectLayer:getChildByTag(10+idx),"CCSprite")
            if sp then
                local checkSp = tolua.cast(sp:getChildByTag(5),"CCSprite")
                if checkSp then
                    checkSp:setVisible(flag)
                end
            end
        end
        local idx = tag - 100
        if selectIdx ~= idx then
            setCheckFunc(selectIdx,false)
            selectIdx = idx
            setCheckFunc(selectIdx,true)
        end
    end

    -- local sp = G_addSp(self.selectLayer, ccp(25,self.conH - 100), "dockRefit_circle.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1})
    -- G_addWrapLb(sp, getCenterPoint(sp), self.bulletIdx, 30, 275, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorBlack, isBold=true})

    local posX = 135
    local posY = self.conH - 25
    local cellHeight = 110
    local bulletPercent = dockRefitVoApi:getBulletValuePurifyPercent(curBulletKey,wData,self.showType==1)
    for k, v in pairs(bulletList) do
        local bSkillCfg = dockRefitVoApi:getBulletCfg(v)
        if bSkillCfg.bullet == curBulletId then
            selectIdx = k
            if curSelect == nil then
                curSelect = k
            end
        end
        local sp = G_addSp(self.selectLayer, ccp(posX,posY), "dockRefit_bullet"..bSkillCfg.bullet..".png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
        local lb = G_addWrapLb(self.selectLayer, ccp(posX+G_getW(sp)+15,posY+10), dockRefitVoApi:getBulletDesc(v,bulletPercent), G_getLS(20,16), 235, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
        
        if self.showType == 2 then
            local checkBgSp = G_addSp(self.selectLayer, ccp(G_getPx(lb)+G_getW(lb)+10,G_getPy(lb)-15), "newUI_checkBg_1.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1,tag=10+k})
            local touchSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkBg_1.png", {layerNum=self.layerNum, callFun=clickHandler, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=-1,tag=100+k})
            touchSp:setVisible(false)
            local checkSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkFlag_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=5})
            checkSp:setVisible(k==selectIdx)
        end

        posY = posY - cellHeight
    end
    
    if self.showType == 2 then
        local function changeHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if curSelect == selectIdx then
                self:close()
                do return end
            end
            local function changeCallBack()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                self.operateFlag = true
                self:close()
            end
            dockRefitVoApi:requestWeaponChangeBullet(changeCallBack,self.wKey,bulletList[selectIdx])
        end
        local changeItem = G_addBtn(self.selectLayer, self.layerNum, ccp(0,0), getlocal("heroMiniSter_lb27"), "newUI_btn4.png","newUI_btn4.png", changeHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
        changeItem:setPosition(self.conW/2, 40)
    end
end