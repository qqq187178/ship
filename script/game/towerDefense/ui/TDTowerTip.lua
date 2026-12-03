TDTowerTip=commonDialog:new()

function TDTowerTip:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    return nc
end

function TDTowerTip:showDialog(layerNum, towerVo)
    self.towerVo=towerVo
    self.bkgW=500
    self.bkgH=680
    self.isMask=isMask
    local openDialog=TDTowerTip:new(layerNum)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(self.bkgW,self.bkgH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function TDTowerTip:initTableView()
    local needShipCfg=self.towerVo.cfg.needShip
    if  needShipCfg ~= nil then
        local needShipId=tonumber(RemoveFirstChar(needShipCfg[1]))
        local hasShipNum=tankVoApi:getTankCountByItemId(needShipId)
        local needShipNum=needShipCfg[2]
        local btnEnabled=hasShipNum>=needShipNum
    end
    if btnEnabled == true and self.towerVo.isLock == true then
    else
        chapterTaskVoApi:stopCurStep()
    end
    
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end
    if self.closeBtn then
        self.closeBtn:setOpacity(0)
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    
    local function closeFun()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(G_SW,G_SH)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg)

    local colorTb={
        ccc3(255,165,58),--橙
        ccc3(255,88,88),--红
        ccc3(101,206,255),--蓝
        ccc3(95,241,119),--绿
        ccc3(188,128,255),--紫
    }
    local curColor=colorTb[self.towerVo.colorType]
    local bkg=G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "td_bag_bkg5.png", CCRect(80,80,1,1), CCSizeMake(self.bkgW,self.bkgH), {anchorCcp=ccp(0.5,0.5)})
    -- local shipName=self.towerVo.cid
    -- G_addLb(bkg, ccp(self.bkgW*0.5,self.bkgH-25), shipName, G_getLS(22,16), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorWhite})

    G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)-15), "td_tip_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})

    local closeBtnItem = GetButtonItem("td_bag_btn_close.png","td_bag_btn_close.png","td_bag_btn_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bkgW-20,self.bkgH-20))
    bkg:addChild(closeBtn,10)

    local vo=self.towerVo
    -- local descBkg=G_addScale9Sp(bkg, ccp(self.bkgW*0.5, 10), "xxl_p_jn.png", CCRect(100,40,1,1), CCSizeMake(self.bkgW-10,150), {anchorCcp=ccp(0.5,0)})
    
    -- local shipDesc=getlocal("att_descatt_descatt_descatt_descatt_descatt_desc")
    -- G_addWrapLb(descBkg, G_getC(descBkg), shipDesc, G_getLS(22,16), self.bkgW-20, {anchorCcp=ccp(0.5, 0.5), fColor=G_orangeBtnColor, lbType="center"})

    -- local sbkg=G_addSp(bkg, ccp(1, self.bkgH-50), "xxl_p_img5.png", {anchorCcp=ccp(0,1)})
    -- sbkg:setColor(curColor)
    local needShipCfg=self.towerVo.cfg.needShip
    if self.towerVo.isLock==true and  needShipCfg ~= nil then
        local needShipCfg=self.towerVo.cfg.needShip
        local needShipId=tonumber(RemoveFirstChar(needShipCfg[1]))
        local hasShipNum=tankVoApi:getTankCountByItemId(needShipId)
        local needShipNum=needShipCfg[2]
        local shipName=getlocal(tankCfg[needShipId].name)
        local btnEnabled=hasShipNum>=needShipNum

        local function openLockHandler()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.towerDefence then
                    TDSelectChapterVoApi:update(sData.data.towerDefence)
                    
                    self:showUnLockEff()
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb28"),30)
                    eventDispatcher:dispatchEvent("Event_refresh_bag_tower")
                end
            end
            socketHelper:towerDefence_unlock(self.towerVo.cid, realSwitchSubTab)
        end
        local color=G_ColorRed
        if hasShipNum>=needShipNum then
            color=G_ColorEquipGreen
        end
        G_addWrapLb(bkg, ccp(self.bkgW*0.5, 92), getlocal("td_lb13",{hasShipNum, needShipNum, shipName}), G_getLS(18,14), 440, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=color})
        G_addBtn(bkg, self.layerNum, ccp(self.bkgW*0.5, 20), getlocal("xxl_fight_lb19"), "td_sel_btn1.png", "td_sel_btn1.png", openLockHandler, {anchorCcp=ccp(0.5,0), childNum=2, enabled=btnEnabled})
    end
    
    local tower=TDTowerSp:new(self.towerVo, bkg, self.layerNum, true)
    tower.bkgSp:setScale(2.8)
    tower.bkgSp:setAnchorPoint(ccp(0.5,0.5))
    tower.bkgSp:setPosition(self.bkgW*0.5, self.bkgH-180)

    if self.towerVo.isLock==true then
        local function callFun()
            TDTowerTip:showDialog(self.layerNum+1, self.towerVo)
        end
        G_addSp(tower.shipSp, ccp(G_getW(tower.shipSp)-15,10), "td_sel_lock.png", {anchorCcp=ccp(1,0), scale=1})
        G_addScale9Sp(bkg, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(G_getW(tower.bkgSp), G_getH(tower.bkgSp)+20), {anchorCcp=ccp(0,0), childNum=3, opacity=0, layerNum=self.layerNum, callFun=callFun})
    end

    local sx=80
    local sy=300
    local idxTb={4,2,1,3}
    local descTb=self:getSxTb()
    for i=1,4 do
        local idx=idxTb[i]
        sy=sy-40
        G_addSp(bkg, ccp(sx, sy), "td_icon_sx"..idx..".png", {anchorCcp=ccp(0,0.5)})
        local descStr=descTb[idx]
        G_addWrapLb(bkg, ccp(sx+50, sy), getlocal("td_lb_sx"..idx, {descStr}), G_getLS(20,16), self.bkgW-120, {anchorCcp=ccp(0,0.5)})
    end

    return self.bgLayer
end

function TDTowerTip:getSxTb()
    local cfg=self.towerVo.cfg
    local lbTb={}

    for k,v in pairs(cfg.speedDesc) do
        if lbTb[1] then
            lbTb[1]=lbTb[1].."/"..getlocal("td_speed"..v)
        else
            lbTb[1]=getlocal("td_speed"..v)
        end
    end

    for k,v in pairs(cfg.dmg) do
        if lbTb[2] then
            if cfg.type==4 then
                lbTb[2]=lbTb[2].."/"..(v[1]*5).."~"..(v[3]*5)
            else
                lbTb[2]=lbTb[2].."/"..(v*5)
            end
        else
            if cfg.type==4 then
                lbTb[2]=(v[1]*5).."~"..(v[3]*5)
            else
                lbTb[2]=(v*5)
            end
        end
    end
    for k,v in pairs(cfg.attackRange) do
        if lbTb[3] then
            lbTb[3]=lbTb[3].."/"..v
        else
            lbTb[3]=v
        end
    end
    -- if cfg.type==1 then
        local paramTb={}
        lbTb[4]=getlocal("td_lb_towerDesc"..cfg.type, paramTb)
    -- end
    return lbTb
end

function TDTowerTip:showUnLockEff()
    local function clkFun()
        if self.unlockBkg then
            self.unlockBkg:removeFromParentAndCleanup(true)
            self.unlockBkg=nil
            self:close()
        end
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state == "end" then
            chapterTaskVoApi:stopCurStep()
            G_closeAllCommonDialog()
            G_closeAllSmallDialog()
            chapterTaskGuide:toNextStep({index=4,havePanel=true},"chapterTask",curStep,curIdx)
        end
    end
    self.unlockBkg=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=20, opacity=180, touchNum=20, layerNum=self.layerNum, callFun=clkFun})

    local dbBkg=G_addSp(self.unlockBkg, ccp(G_SW*0.5, G_SH*0.5), "td_unlock_sp1.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
    local sx=G_getW(dbBkg)*0.5
    local sy=G_getH(dbBkg)*0.5

    -- 中心的的面板和光晕（包括建筑）缩放动画20%-100% 0.133秒
    local cBkgSp=G_addSp(dbBkg, ccp(sx, sy), "td_unlock_sp1.png", {anchorCcp=ccp(0.5,0.5), scale=0.2})
    E_scaleTo(cBkgSp, 1, 0.133)

    -- 中心的的面板和光晕（包括建筑）缩放动画20%-100% 0.133秒
    -- 建筑后面的光晕，旋转速度24秒一圈
    local cLightSp=G_addSp(dbBkg, ccp(sx, sy), "td_unlock_sp3.png", {anchorCcp=ccp(0.5,0.5), scale=0.2})
    E_scaleTo(cLightSp, 1, 0.133)
    E_rotateBy(cLightSp, 360, 24, {isForever=true})

    -- 标题缩放动画：X轴25%-100% 用时0.1秒
    local titleSp=G_addSp(dbBkg, ccp(sx, sy+193), "td_unlock_sp2.png", {anchorCcp=ccp(0.5,0.5), scale=0.25})
    E_scaleTo(titleSp, 1, 0.1)

    -- 标题字淡入动画0.25秒
    local titleLb=G_addLb(dbBkg, ccp(sx, sy+220), getlocal("ac_ryml_lb18"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    E_fadeIn(titleLb, 0.25)

    -- 中心的的面板和光晕（包括建筑）缩放动画20%-100% 0.133秒
    local tower=TDTowerSp:getSp(self.towerVo, dbBkg, ccp(sx,sy))
    tower:setScale(0.2)
    E_scaleTo(tower, 1, 0.133)

    -- 左翼动画：0.17秒后做淡入动画，用时0.1秒
    local leftSp=G_addSp(dbBkg, ccp(sx-195, sy), "td_unlock_sp4.png", {anchorCcp=ccp(0.5,0.5), scale=1})
    E_fadeIn(leftSp, 0.1, nil, 0.17)

    -- 左翼光晕动画：0.17秒后做淡入动画，用时0.1秒   然后淡出，用时0.5秒。
    local leftLightSp=G_addSp(dbBkg, ccp(sx-195, sy), "td_unlock_sp5.png", {anchorCcp=ccp(0.5,0.5), scale=1})
    E_fadeIn(leftLightSp, 0.1, nil, 0.17)
    E_fadeOut(leftLightSp, 0.5, nil, 0.27)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE
    leftLightSp:setBlendFunc(blendFunc)

    -- 左翼动画：0.17秒后做淡入动画，用时0.1秒
    local rightSp=G_addSp(dbBkg, ccp(sx+195, sy), "td_unlock_sp6.png", {anchorCcp=ccp(0.5,0.5), scale=1})
    rightSp:setScaleX(-1)
    E_fadeIn(rightSp, 0.1, nil, 0.17)

    -- 左翼光晕动画：0.17秒后做淡入动画，用时0.1秒   然后淡出，用时0.5秒。
    local rightLightSp=G_addSp(dbBkg, ccp(sx+195, sy), "td_unlock_sp7.png", {anchorCcp=ccp(0.5,0.5), scale=1})
    rightLightSp:setScaleX(-1)
    E_fadeIn(rightLightSp, 0.1, nil, 0.17)
    E_fadeOut(rightLightSp, 0.5, nil, 0.27)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE
    rightLightSp:setBlendFunc(blendFunc)

    -- 序列帧播放速度0.05秒每张图  解锁光效放大一倍
    G_addOneEff(dbBkg, ccp(sx, sy), 13, "td_unlock_eff",{delay=0.05, isOne=true, scale=2})

    G_addBtn(dbBkg, self.layerNum, ccp(sx, sy-300), getlocal("confirm"), "td_sel_btn1.png", "td_sel_btn1.png", clkFun, {anchorCcp=ccp(0.5,0.5)})
end

function TDTowerTip:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




