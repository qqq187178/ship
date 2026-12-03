-- 联合军演 灭火小面板
unionDrillOutFireSD=smallDialog:new()
function unionDrillOutFireSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function unionDrillOutFireSD:init(layerNum,parent,islandKey)

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 500
    self.dialogHeight = 532
    self.islandKey = islandKey

    local islandData = unionDrillVoApi:getMemberData(islandKey)
    local fireLv = islandData[14]
    local bkgPic = fireLv>0 and "unionDrill_fireBkg.png" or "unionDrill_frdBkg.png"

    self.dialogLayer=CCLayer:create()
    self.bgLayer = G_addSp(self.dialogLayer, ccp(G_SW*0.5,G_SH*0.5), bkgPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    self:refreshContent()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- touchDialogBg:setOpacity(222)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,0)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

     self:show()
end

function unionDrillOutFireSD:refreshContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("invader_info_bg.png",CCRect(210, 150, 1, 1),function()end)
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.contentBg:setPosition(getCenterPoint(self.bgLayer))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local posY = self.dialogHeight-150
    local fireBkg = G_addSp(self.contentBg, ccp(self.dialogWidth*0.5,posY), "unionDrill_fire.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    fireBkg:setOpacity(0)

    local picName,isShowSkin = unionDrillVoApi:getIslandPic(self.islandKey)
    local islandSp = CCSprite:createWithSpriteFrameName(picName)
    islandSp:setPosition(G_getC(fireBkg))
    fireBkg:addChild(islandSp)

    local islandData = unionDrillVoApi:getMemberData(self.islandKey)
    local fireLv = islandData[14]
    if fireLv>0 then
        G_addSp(fireBkg, ccp(0,0), "unionDrill_fire.png", {anchorCcp=ccp(0,0), childNum=5})
    end

    if isShowSkin==true then
        G_getMainBuildAddSkin(islandData[15],islandSp)
    end

    local wallId = islandData[22]
    if wallId and wallId~=0 then
        local showScaleCfg = {w7=0.75, w12=0.65}
        local showScale = showScaleCfg["w"..wallId]
        G_getMainBuildAddWall(wallId, islandSp, {scale1 = showScale,isWorld = true})
    end

    local nowValue = islandData[13] or 0
    local maxValue = islandData[9] or 0
    posY=posY-80
    local boomLb = GetTTFLabel(getlocal("player_boom_info",{nowValue.."/"..maxValue}),G_t5)
    boomLb:setAnchorPoint(ccp(0.5,1))
    boomLb:setPosition(self.dialogWidth/2,posY)
    self.contentBg:addChild(boomLb)

    posY=posY-60
    AddProgramTimer(self.contentBg,ccp(self.dialogWidth/2,posY),110,120,timerStr,"unionDrill_fire_proBkg.png","unionDrill_fire_pro.png",130,1,1)
    local timerSpriteLv = self.contentBg:getChildByTag(110)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage((nowValue/maxValue)*100)
    
    posY=posY-32
    local fireLevel = islandData[14] or 0
    local statusStr = getlocal("unionDrill_fireLevel0")
    local statusColor = G_ownedColor
    local statusDescStr = getlocal("unionDrill_fireLevelDesc0")
    if fireLevel>0 then
        statusStr = getlocal("unionDrill_fireLevel1").." "..G_LV()..fireLevel
        statusColor = G_notOwnedColor
        statusDescStr = getlocal("unionDrill_fireLevelDesc1",{unionDrillCfg.main.fireTime,unionDrillCfg.main.firePara[fireLevel] or 125})
    end
    local statusLb = GetTTFLabel(statusStr,G_t4)
    statusLb:setPosition(self.dialogWidth*0.5, posY)
    statusLb:setColor(statusColor)
    self.contentBg:addChild(statusLb)

    posY=posY-28
    local statusDescLb = GetTTFLabelWrap(statusDescStr,G_getLS(22,18),CCSizeMake(self.contentBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    statusDescLb:setAnchorPoint(ccp(0.5,1))
    statusDescLb:setPosition(self.dialogWidth/2,posY)
    self.contentBg:addChild(statusDescLb)

    local outFireNeedGems = unionDrillVoApi:getOutFireNeedGems(fireLevel)
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if outFireNeedGems>playerVoApi:getGems() then --金币不足
            GemsNotEnoughDialog(nil,nil,outFireNeedGems-playerVoApi:getGems(),self.layerNum+2,outFireNeedGems)
        else
            local function confirm()
                local function requestCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        playerVoApi:setGems(playerVoApi:getGems()-outFireNeedGems)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        self:refreshContent()
                    end
                end
                socketHelper:unionDrillTroopOutFire(requestCallBack,unionDrillVoApi:getMyRoomId(),outFireNeedGems)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("unionDrill_outFirePrompt",{outFireNeedGems}),nil,self.layerNum+1)
        end
    end
    local sureItem=GetButtonItem("newBtn_miehuo.png","newBtn_miehuo.png","newBtn_miehuo.png",sureHandler,nil,"",20)
    sureItem:setAnchorPoint(ccp(0.5,1))
    sureItem:setPosition(self.dialogWidth/2,95)
    sureItem:setScale(0.85)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(sureMenu)

    local lbW=220
    G_addWrapLb(sureItem, ccp(33-lbW*0.5, 0), getlocal("unionDrill_outFire"), 22, lbW, {anchorCcp=ccp(0,1), lbType="center"})

    if fireLevel>0 then
        local gemsIconSp=CCSprite:createWithSpriteFrameName("IconGold.png")
        gemsIconSp:setAnchorPoint(ccp(0.5,0.5))
        gemsIconSp:setPosition(sureItem:getPositionX()-20,sureItem:getPositionY()+gemsIconSp:getContentSize().height/2-3)
        self.contentBg:addChild(gemsIconSp)

        local costGemsLb=GetTTFLabel(outFireNeedGems,G_t5)
        costGemsLb:setAnchorPoint(ccp(0,0.5))
        costGemsLb:setPosition(gemsIconSp:getPositionX()+gemsIconSp:getContentSize().width/2,gemsIconSp:getPositionY())
        if outFireNeedGems>playerVoApi:getGems() then
            costGemsLb:setColor(G_ColorRed)
        end
        self.contentBg:addChild(costGemsLb)
    end

    if fireLevel<=0 then
        sureItem:setEnabled(false)
    end
end

function unionDrillOutFireSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

    spriteController:removeTexture("public/unionDrill/unionDrill_outFireBg.jpg")
end




