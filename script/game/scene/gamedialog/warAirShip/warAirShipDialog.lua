-- 战争飞艇 主面板
warAirShipDialog=commonDialog:new()

function warAirShipDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.canFastTick=false
    return nc
end

function warAirShipDialog:dispose()
    self.canFastTick=false
   if self.quanSp2 then
        self.quanSp2:stopAllActions()
        self.quanSp2:removeFromParentAndCleanup(true)
        self.quanSp2=nil
    end
    if self.quanSp3 then
        self.quanSp3:stopAllActions()
        self.quanSp3:removeFromParentAndCleanup(true)
        self.quanSp3=nil
    end
    if self.quanSp4 then
        self.quanSp4:stopAllActions()
        self.quanSp4:removeFromParentAndCleanup(true)
        self.quanSp4=nil
    end
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    
    G_rp("public/warAirShip/warAirShip", 1)
    G_rp("public/airshipSkin/asSkinImages")
    G_rj("public/warAirShip/warAirShipBkg.jpg")
end

function warAirShipDialog:initTableView()
    local function callFun()
        self:initUI()
    end
    warAirShipVoApi:reqData(self, callFun)

    -- todo
end

function warAirShipDialog:initUI()

    local bvo=buildingVoApi:getBuildiingVoByBId(116)
    if warAirShipVoApi:checkSysOpen() and bvo.level==0 then
        eventDispatcher:dispatchEvent("guid.warship.start")
    end

    G_ap("public/warAirShip/warAirShip", 1, true)
    -- 飞艇皮肤
    G_ap("public/airshipSkin/asSkinImages")

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local bsy=G_SH-80
    local bkgSp=G_addSp_noPlist(self.bgLayer, "public/warAirShip/warAirShipBkg.jpg", ccp(G_SW*0.5, bsy), {anchorCcp=ccp(0.5,1)})
    if G_getH(bkgSp)<bsy then
        bkgSp:setScaleY(bsy/G_getH(bkgSp))
    end
    self.bkgSp=bkgSp

    G_addSp(self.bgLayer, ccp(0,G_SH-80), "warAirShip_main_img4.png", {anchorCcp=ccp(0,1), childNum=100})
    G_addSp(self.bgLayer, ccp(G_SW, 180), "warAirShip_main_img3.png", {anchorCcp=ccp(1,0), childNum=100})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-120), 7, "airship_info", {scale=1.2, childNum=120})

    self:initBtnList()
    self:showEff()
end

function warAirShipDialog:showEff()
    local shipX=G_SW*0.5
    local shipY=G_SH-480
    local curUseShipId=warAirShipVoApi:getCurUseShipId()
    
    local shipSp=G_showAirShip(curUseShipId)
    shipSp:setPosition(ccp(shipX+629, shipY+370))
    self.bgLayer:addChild(shipSp, 100)
    self.shipSp=shipSp
   
    local function showLvFun()
        self:showLvBtnEff(shipX, shipY)
    end

    local moveTo=CCMoveTo:create(2, ccp(shipX, shipY))
    local delay= CCDelayTime:create(0.67)
    local EaseExponential = CCEaseExponentialOut:create(moveTo)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(EaseExponential)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(seq)

    local up=CCMoveBy:create(3,CCPointMake(0,12))
    local down=CCMoveBy:create(3,CCPointMake(0,-12))
    local delay= CCDelayTime:create(2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(up)
    acArr:addObject(down)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(CCRepeatForever:create(seq))

    if warAirShipVoApi:getCurUseShipCanLv()==true then
        E_dealyFun(self.bgLayer, 1, showLvFun)
    end

    self.smallShip=G_addSp(self.bgLayer, ccp(-180, G_SH-420), "warAirShip_main_img1.png", {anchorCcp=ccp(0,0), childNum=80})
    self.bigShip=G_addSp(self.bgLayer, ccp(-100,-120), "warAirShip_main_img2.png", {anchorCcp=ccp(0,0), childNum=80})
   
    self.cloud1=G_addSp(self.bgLayer, ccp(-600,180), "warAirShip_cloud1.png", {anchorCcp=ccp(0,0), childNum=60})
    self.cloud2=G_addSp(self.bgLayer, ccp(-150,G_SH*0.2), "warAirShip_cloud2.png", {anchorCcp=ccp(0,0), childNum=60})
    self.cloud3=G_addSp(self.bgLayer, ccp(-83,G_SH-500), "warAirShip_cloud3.png", {anchorCcp=ccp(0,0), childNum=60})

    self.canFastTick=true
end

function warAirShipDialog:showLvBtnEff(sx, sy)
    local bkgSp=G_addSp(self.bgLayer, ccp(sx+100, sy-80), "warAirShip_main_lvSp4.png", {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=120})
    self.lvBkg=bkgSp

    local cpos=G_getC(bkgSp)
    self.quanSp2=G_addSp(bkgSp, cpos, "warAirShip_main_lvSp2.png", {anchorCcp=ccp(0.5, 0.5)})
    self.quanSp3=G_addSp(bkgSp, cpos, "warAirShip_main_lvSp3.png", {anchorCcp=ccp(0.5, 0.5)})
    self.quanSp4=G_addSp(bkgSp, cpos, "warAirShip_main_lvSp4.png", {anchorCcp=ccp(0.5, 0.5)})
    G_addSp(bkgSp, ccp(cpos.x+60, cpos.y), "warAirShip_main_lvSp5.png", {anchorCcp=ccp(0.5, 0.5)})
    local arrowSp=G_addSp(bkgSp, cpos, "warAirShip_main_lvSp1.png", {anchorCcp=ccp(0.5, 0.5), chailNum=100})

    local function showFun()
        self.quanSp4:setOpacity(0)
        self.quanSp4:setScale(0.65)

        local rotate = CCRotateBy:create(3,360)
        local repeatForever1 = CCRepeatForever:create(rotate)
        local reverseBy1 = rotate:reverse()
        local repeatForever2 = CCRepeatForever:create(reverseBy1)
        self.quanSp2:runAction(repeatForever1)
        self.quanSp3:runAction(repeatForever2)

        local acArr=CCArray:create()
        local scaleTo = CCScaleTo:create(1.7, 1.5, 1.5)
        local acDelay = CCDelayTime:create(0.83)
        acArr:addObject(scaleTo)
        local seq=CCSequence:create(acArr)
        self.quanSp4:runAction(CCRepeatForever:create(seq))

        local acArr=CCArray:create()
        local fadeIn=CCFadeIn:create(0.5)
        local fadeOut=CCFadeOut:create(1.2)
        local acDelay = CCDelayTime:create(0.83)
        acArr:addObject(fadeIn)
        acArr:addObject(fadeOut)
        acArr:addObject(acDelay)
        local seq=CCSequence:create(acArr)
        self.quanSp4:runAction(CCRepeatForever:create(seq))
    end

    arrowSp:setScale(2)
    self.quanSp2:setScale(3)
    self.quanSp3:setScale(4)
    E_scaleTo(arrowSp, 1, 0.4)
    E_scaleTo(self.quanSp2, 1, 0.47)
    E_scaleTo(self.quanSp3, 1, 0.53, showFun)
end

function warAirShipDialog:fastTick()
    if self.canFastTick==false then
        do return end
    end

    local speed=36
    local px=G_getPx(self.smallShip)+12/speed
    local py=G_getPy(self.smallShip)+4/speed
    self.smallShip:setPosition(px, py)
    if px>G_SW*1.5 then
        self.smallShip:setPosition(-100, G_SH-420)
    end

    local px=G_getPx(self.bigShip)+30/speed
    local py=G_getPy(self.bigShip)+20/speed
    self.bigShip:setPosition(px, py)
    if px>G_SW*2 then
        self.bigShip:setPosition(-180,-120)
    end

    local px=G_getPx(self.cloud1)+45/speed
    self.cloud1:setPositionX(px)
    if px>G_SW then
        self.cloud1:setPositionX(-1600)
    end

    local px=G_getPx(self.cloud2)+16/speed
    local py=G_getPy(self.cloud2)+2/speed
    self.cloud2:setPosition(px, py)
    if px>G_SW then
        self.cloud2:setPosition(-1150,G_SH*0.2)
    end

    local px=G_getPx(self.cloud3)+6/speed
    local py=G_getPy(self.cloud3)+1/speed
    self.cloud3:setPosition(px, py)
    if px>G_SW then
        self.cloud3:setPosition(-830,G_SH-500)
    end

end

function warAirShipDialog:resetUi()
    self.canFastTick=false

    local shipX=G_SW*0.5
    local shipY=G_SH-480
    if self.shipSp then
        self.shipSp:stopAllActions()
        self.shipSp:removeFromParentAndCleanup(true)
        self.shipSp=nil
    end

    local curUseShipId=warAirShipVoApi:getCurUseShipId()
    local shipSp=G_showAirShip(curUseShipId)
    shipSp:setPosition(ccp(shipX, shipY))
    self.bgLayer:addChild(shipSp, 100)
    self.shipSp=shipSp

    local canLv=warAirShipVoApi:getCurUseShipCanLv()
    if self.lvBkg and canLv==false then
        self.lvBkg:removeFromParentAndCleanup(true)
        self.lvBkg=nil
    elseif self.lvBkg==nil and canLv==true then
        self:showLvBtnEff(shipX, shipY)
    end

    self:refreshDesc()
    self.canFastTick=true
end

function warAirShipDialog:refreshDesc()
    local curUseShipId=warAirShipVoApi:getCurUseShipId()
    local curShipInfo=warAirShipStrengApi:getInfoById(curUseShipId)
    local buildLv=warAirShipVoApi:getBuildLv()
    if buildLv>0 then
        if self.descBg ~= nil and tolua.cast(self.descBg, "LuaCCScale9Sprite") then
            self.descBg:removeFromParentAndCleanup(true)
            self.descBg = nil
        end
        local buffValue=warAirShipVoApi:getNzBuffByAirshipId(curUseShipId)
        local showValue = G_keepNumber(buffValue, 4) * 100

        local showStr = getlocal("buff_name_"..curShipInfo.cfg.buffType, {showValue})
        local descBg = G_addScale9Sp(self.bgLayer, ccp(20, 230), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(600, 90), {anchorCcp=ccp(0,0.5), opacity=120, childNum=101} )
        G_addLb(descBg, ccp(G_getW(descBg)*0.5, G_getH(descBg)*0.5 + 5), getlocal("warAirShip_main_nzsx"), G_getLS(22,20), {anchorCcp=ccp(0.5, 0)})
        G_addLb(descBg, ccp(G_getW(descBg)*0.5, G_getH(descBg)*0.5 - 5), showStr, G_getLS(22,20), {anchorCcp=ccp(0.5, 1), fColor=G_ColorGreenNew})
        self.descBg = descBg
    end
end
function warAirShipDialog:initBtnList()

    -- 皮肤
    if warAirShipVoApi:skinIsOpen() == true then
        local function showSkinDialog()
            local function refreshShowSkin() -- 刷新展示的皮肤

            end
            warAirShipVoApi:getSkinDialog(refreshShowSkin, self.layerNum+1)
        end
        local btn, menu, lb = G_addBtn(self.bgLayer, self.layerNum, ccp(70, G_SH - 150), getlocal("asSkin_title"), "asSkin_enterIcon.png","asSkin_enterIcon.png", showSkinDialog, {anchorCcp=ccp(0.5,0.5), childNum=101})
        lb:setPositionY(0)
    end

    -- 下面的一排
    local btnBkg=G_addScale9Sp(self.bgLayer, ccp(0,0), "warAirShip_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW,180), {anchorCcp=ccp(0,0), childNum=101} )
    local sy=G_getH(btnBkg)*0.5

    self:refreshDesc()
    -- 升级
    local function buildFun()
        G_goto(GT_build, self.layerNum+1, nil, {bid=116, noCloseAll=true})
    end
    local btn=G_addBtn(btnBkg, self.layerNum, ccp(90, sy), getlocal("warAirShip_btn_sj"), "warAirShip_main_buildBtn.png","warAirShip_main_buildBtn.png", buildFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local btnLb=tolua.cast(btn:getChildByTag(11),"CCLabelTTF")
    btnLb:setPositionY(G_getPy(btnLb)-52)

    -- 强化
    local function callFun()
        self:resetUi()
    end
    local function strengFun()
       warAirShipVoApi:showStrengDialog(callFun, self.layerNum+1)
    end
    local btn=G_addBtn(btnBkg, self.layerNum, ccp(244, sy), getlocal("warAirShip_btn_qh"), "warAirShip_main_strengBtn.png","warAirShip_main_strengBtn.png", strengFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local btnLb=tolua.cast(btn:getChildByTag(11),"CCLabelTTF")
    btnLb:setPositionY(G_getPy(btnLb)-52)

    -- 仓库
    local function storeFun()
        warAirShipVoApi:showStoreDialog(self.layerNum+1)
    end
    local btn=G_addBtn(btnBkg, self.layerNum, ccp(398, sy), getlocal("warAirShip_btn_ck"), "warAirShip_main_storeBtn.png","warAirShip_main_storeBtn.png", storeFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local btnLb=tolua.cast(btn:getChildByTag(11),"CCLabelTTF")
    btnLb:setPositionY(G_getPy(btnLb)-52)

    -- 生产
    local function getFun()
       warAirShipVoApi:showGetDialog(self.layerNum+1)
    end
    local btn=G_addBtn(btnBkg, self.layerNum, ccp(550, sy), getlocal("warAirShip_btn_hq"), "warAirShip_main_getBtn.png","warAirShip_main_getBtn.png", getFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local btnLb=tolua.cast(btn:getChildByTag(11),"CCLabelTTF")
    btnLb:setPositionY(G_getPy(btnLb)-52)
end

function warAirShipDialog:tick()
    if self.canFastTick==true then
        local canLv=warAirShipVoApi:getCurUseShipCanLv()
        if self.lvBkg and canLv==false then
            self.lvBkg:removeFromParentAndCleanup(true)
            self.lvBkg=nil
        elseif self.lvBkg==nil and canLv==true then
            self:showLvBtnEff(shipX, shipY)
        end
    end
end

