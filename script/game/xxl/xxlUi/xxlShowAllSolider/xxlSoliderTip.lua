xxlSoliderTip=commonDialog:new()

function xxlSoliderTip:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    return nc
end

function xxlSoliderTip:showDialog(layerNum, shipVo, isMask)
    self.shipVo=shipVo
    self.bkgW=464
    self.bkgH=550
    self.isMask=isMask
    local openDialog=xxlSoliderTip:new(layerNum)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(self.bkgW,self.bkgH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function xxlSoliderTip:initTableView()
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
    local curColor=colorTb[self.shipVo.colorType]
    local bkg=XXL_getScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "xxl_p_img4.png", CCRect(168,50,1,1), CCSizeMake(self.bkgW,self.bkgH), {anchorCcp=ccp(0.5,0.5)})
    local shipName=getlocal(tankCfg[self.shipVo.tid].name)
    XXL_getLb(bkg, ccp(self.bkgW*0.5,self.bkgH-25), shipName, G_getLS(22,16), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorWhite})

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bkgW-closeBtnItem:getContentSize().width,self.bkgH))
    bkg:addChild(closeBtn)

    local vo=self.shipVo
    local descBkg=XXL_getScale9Sp(bkg, ccp(self.bkgW*0.5, 10), "xxl_p_jn.png", CCRect(100,40,1,1), CCSizeMake(self.bkgW-10,150), {anchorCcp=ccp(0.5,0)})
    local parmTb1={vo.percent*vo.attNum, vo.para[5]*100, vo.targetNum}
    local parmTb2={vo.percent*vo.attNum, vo.turn, vo.para[5]}
    local parmTb3={vo.percent*vo.attNum, vo.para[5]*100, vo.targetNum}
    local parmTb4={vo.percent*vo.attNum, vo.para[5]}
    local parmTb5={vo.para[5]}
    local pTb={parmTb1,parmTb2,parmTb3,parmTb4,parmTb5}
    local shipDesc=getlocal("xxl_skill_desc"..vo.skill, pTb[vo.skill])
    XXL_getWrapLb(descBkg, XXL_getCenterP(descBkg), shipDesc, G_getLS(22,16), self.bkgW-20, {anchorCcp=ccp(0.5, 0.5), fColor=G_orangeBtnColor, lbType="center"})

    local sbkg=XXL_getSp(bkg, ccp(1, self.bkgH-50), "xxl_p_img5.png", {anchorCcp=ccp(0,1)})
    sbkg:setColor(curColor)

    if self.isMask==true and self.shipVo.isLock==true then
        local maskSp=XXL_getScale9Sp(bkg, ccp(1, self.bkgH-50), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(XXL_getW(sbkg), XXL_getH(sbkg)), {anchorCcp=ccp(0,1), childNum=2, opacity=200})

        local cx=XXL_getCx(maskSp)
        local cy=XXL_getCy(maskSp)
        local lockType=self.shipVo.unlockType
        local lockNum=self.shipVo.unlockPara
        local descStr=getlocal("xxl_fight_lb2"..lockType, {lockNum})
        XXL_getWrapLb(maskSp, ccp(cx, cy+20), descStr, G_getLS(22,18), XXL_getW(sbkg)-20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed, lbType="center"})

        local function openLockHandler()
            local needCost=0
            local needChapter=0
            local needShip=0
            if lockType==2 then
                needCost=lockNum
            elseif lockType==1 then
                needChapter=lockNum
            elseif lockType==3 then
                needShip=lockNum
            end

            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sxrpg then
                    xxlMag:ins():updateData(sData.data.sxrpg)
                    self:close()

                    if needCost>0 then
                        local diffGems = playerVoApi:getGems()-needCost
                        playerVoApi:setValue("gems",diffGems)
                    elseif needShip>0 then
                        local tanNum=tankVoApi:getTankCountByItemId(self.shipVo.tid)
                        tankVoApi:addTank(self.shipVo.tid, -1*needShip, true)
                    end
                    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb28"),30)
                    eventDispatcher:dispatchEvent("Event_xxl_showAllSolider")
                end
            end

            local function openHandler()
                socketHelper:sxrpg_unlockship(self.shipVo.id, realSwitchSubTab)
            end
            if needCost and needCost>0 then
                G_checkGem(needCost, getlocal("ac_jhxg_lb4",{needCost}),self.layerNum,openHandler)
            elseif needChapter and needChapter>xxlMag:ins().hlayer then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb20", {lockNum}),30)
            elseif needShip and tankVoApi:getTankCountByItemId(self.shipVo.tid)<needShip then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb34"),30)
            else
                openHandler()
            end
        end
        XXL_getBtn(maskSp, self.layerNum, ccp(cx, cy-60), getlocal("xxl_fight_lb19"), "xxl_p_btn1.png", "xxl_p_btn1.png", openLockHandler, {anchorCcp=ccp(0.5,0.5), childNum=2})
    end
    
    XXL_getSp(bkg, ccp(self.bkgW*0.5, self.bkgH-200), self.shipVo.pic, {anchorCcp=ccp(0.5,0.5), scale=1.5})

    for i=1,5 do
        local sx=180+(i-1)*25
        local sy=self.bkgH-65
        local scale=0.8
        if i<=self.shipVo.starNum then
            XXL_getSp(bkg, ccp(sx,sy), "StarIcon.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        else
            XXL_getSp(bkg, ccp(sx,sy), "starIconEmpty.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        end
    end

    local sx=50
    local sy=190
    XXL_getSp(bkg, ccp(sx, sy), "xxl_p_icon_att.png", {anchorCcp=ccp(0,0.5)})
    XXL_getLb(bkg, ccp(sx+50, sy), self.shipVo.attNum, 22, {anchorCcp=ccp(0,0.5)})

    XXL_getSp(bkg, ccp(sx+130, sy), "xxl_p_icon_def.png", {anchorCcp=ccp(0,0.5)})
    XXL_getLb(bkg, ccp(sx+180, sy), self.shipVo.defNum, 22, {anchorCcp=ccp(0,0.5)})

    XXL_getSp(bkg, ccp(sx+260, sy), "xxl_p_icon_hp.png", {anchorCcp=ccp(0,0.5)})
    XXL_getLb(bkg, ccp(sx+310, sy), self.shipVo.maxHp, 22, {anchorCcp=ccp(0,0.5)})

    return self.bgLayer
end

function xxlSoliderTip:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




