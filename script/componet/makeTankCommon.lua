makeTankCommon={

}

function makeTankCommon:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.speedBuff=nil
    nc.resBuff=nil
    nc.resBtnTb={}
    nc.makeTimeTb={}
    nc.makeNum=0
    nc.sid1=1
    nc.sid2=1
    nc.getTimeTb={}
    nc.costLb=nil

    G_ap("boatImage/newUI2/newUI_build")
    G_ap("boatImage/newUI2/newUI_tankFactory")
    G_ap("boatImage/newUI2/newUI_tankFactoryEff", 1, true)
    return nc
end

function makeTankCommon:init(layerNum, bid, tabClkFun)
    
    self.bgLayer=CCLayer:create()
    self.tabClkFun=tabClkFun
    self.bid=bid
    self.layerNum=layerNum

    -- if hcgcVoApi:isOpen()==true and G_getCache("hcgc_task_guid4")=="true" then
    --     self.sid1=2
    --     hcgcGuide:toNextStep(4, 7, "hcgc_task_guid4")
    -- end

    local effSp=G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-364-80), 15, "newUI_boat_eff1_wave", {delay = 0.08, scale = 2, childNum=1})
    if G_isIphoneX() then
        effSp:setPositionY(G_getPy(effSp)-66)
        effSp:setScaleY(2.36)
    end

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-160),nil)--4是上下间隔
    -- self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,2)

    if littleHelperGuide and littleHelperGuide.isGuiding then
        littleHelperGuide:toNextStep()
    end

    self:initPageBtn()

    return self.bgLayer
end

function makeTankCommon:initPageBtn()
    local sy=410
    local cell=self.bgLayer
    local function leftFun()
    end
    G_addBtn(cell, self.layerNum, ccp(10, sy), "", "newUI_arrow_left.png", "newUI_arrow_left.png", leftFun, {anchorCcp=ccp(0,0.5), touchNum=5})

    local function rightFun()
    end
    G_addBtn(cell, self.layerNum, ccp(G_SW-10, sy), "", "newUI_arrow_right.png", "newUI_arrow_right.png", rightFun, {anchorCcp=ccp(1,0.5), touchNum=5})

    local function callbackBtn( ... )
        return self:eventHandlerBtns(...)
    end
    local hdBtn= LuaEventHandler:createHandler(callbackBtn)
    self.tvBtn=LuaCCTableView:createHorizontalWithEventHandler(hdBtn,CCSizeMake(G_SW-160,70),nil)
    self.tvBtn:setPosition(ccp(80,sy-35))
    self.tvBtn:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    cell:addChild(self.tvBtn)

    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq6" then
        if taskCfg.num[2] == 2 then
            chapterTaskVoApi:setGuideState(true,taskCfg,3)
            chapterTaskVoApi:startCurStep()
        end
    end

    local function callFun(taskCfg)
        if taskCfg.type=="jq6" then
            self.sid2=taskCfg.num[2]
        end
    end
    
    local ctb={
        {taskType="jq6", parent=self.bgLayer, posTb=ccp(G_SW*0.75, 50), callFun=callFun},
    }
    G_checkTaskGuide(ctb)
end

function makeTankCommon:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, G_SH-160)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local tankInfoTb=tankVoApi:getAllTankTypeAndCoutByBid2(self.bid)
        self.tCfgTb=tankInfoTb[self.sid1]
        self.tankId=tonumber(self.tCfgTb[self.sid2].cfg.sid)

        -- 未解锁
        local tCfg=self.tCfgTb[self.sid2]
        
        local function lockFun1()
            local tankConfig = self.tCfgTb[self.sid2].cfg

            local lockDesc = nil
            if tCfg.isLock~=0 then
                lockDesc=getlocal("chuanwu_level_require",{tCfg.isLock})
            elseif tCfg.techUnlock == false then
                local techIcon, techName = warTechVoApi:getTechNameAndIcon(tCfg.techId)
                lockDesc=getlocal("chuanwu_warTech_require", {techName})
            elseif self.bid==12 then
                local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
                if bvo.level<1 then
                    lockDesc=getlocal("chuanwu_level_require",{1})
                end
            end

            if lockDesc ~= nil then
                local bkg=G_addScale9Sp(cell, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 350), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=10} )
                G_addWrapLb(bkg, ccp(20, G_getH(bkg)*0.5), lockDesc, 22, 600, {anchorCcp=ccp(0,0.5), childNum=2, lbType="center", fColor=G_ColorRed})
            end
        end

        -- local hCfg=hcgcVoApi:isTaskIngByType_tank("a"..self.tankId)
        -- local function lockFun2()
        --     local bkg=G_addScale9Sp(cell, ccp(0, 0), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 350), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=10, opacity=200} )
        --     if tCfg.isLock>0 then
        --         G_addSp(bkg, ccp(100, G_getH(bkg)*0.5+35), "gai_zhuang_chang_building.png", {anchorCcp=ccp(0.5,0.5), scale=0.2})
        --         local descStr=getlocal("chuanwu_level_require",{tCfg.isLock})
        --         G_addWrapLb(bkg, ccp(130, G_getH(bkg)*0.5+35), descStr, G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), fColor=(tCfg.isLock~=0 and G_ColorRed or G_ColorEquipGreen)})


        --         local function goFun()
        --             G_goto(self.bid, 3, 0)
        --         end
        --         G_addSp(bkg, ccp(580, G_getH(bkg)*0.5+35), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=12, callFun=goFun, scale=1.2})
        --     end

        --     G_addSp(bkg, ccp(100, G_getH(bkg)*0.5-20), "hcgc_mainBtnEff1.png", {anchorCcp=ccp(0.5,0.5), scale=0.5})
            
        --     local needTb=FormatItem(hCfg.need)
        --     local curIdx=hcgcVoApi:getCurTask1Idx()
        --     local canUnlock=true
        --     if hCfg.index==curIdx then
        --         local nameStr=needTb[1].name
        --         local curNum=hcgcVoApi:findCellNum(needTb[1].key)
        --         if curNum<needTb[1].num then
        --             canUnlock=false
        --         end
        --         for i=2,#needTb do
        --             nameStr=nameStr..","..needTb[i].name
        --             local curNum=hcgcVoApi:findCellNum(needTb[i].key)
        --             if curNum<needTb[i].num then
        --                 canUnlock=false
        --             end
        --         end
        --         G_addWrapLb(bkg, ccp(130, G_getH(bkg)*0.5-20), getlocal("hcgc_qs_unlock_sip", {nameStr}), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), fColor=canUnlock==true and G_ColorEquipGreen or G_ColorRed})
        --     else
        --         canUnlock=false
        --         G_addWrapLb(bkg, ccp(130, G_getH(bkg)*0.5-20), getlocal("hcgc_qs_task_pre"), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
        --     end

        --     local function unlockFun()
        --         local function onRequestEnd(fn,data)
        --             local ret,sData=base:checkServerData(data)
        --             if ret==true then
        --                 hcgcVoApi:refreshData(sData.data.mergefactory)
                        
        --                 self.tv:reloadData()
        --                 smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_qs_ship_success"),28)

        --                 if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfTankUnlock then
        --                     newGuidMgr:checkIfTankUnlock()
        --                 end

        --                 if portScene then
        --                     portScene:showHcFX()
        --                 end
        --             end
        --         end
                
        --         for k,v in pairs(needTb) do
        --             hcgcVoApi:delTaskCell(v.key, v.num)
        --         end
        --         local tb, taskInfo=hcgcVoApi:sendCacheData()
        --         socketHelper:mergefactory_task1(tb, taskInfo, onRequestEnd)
        --     end

        --     local function gotoFun()
        --         G_closeAllCommonDialog()
        --         hcgcVoApi:showDialog()
        --     end
        --     local function gotoShipFun()
        --         G_closeAllCommonDialog()
        --         G_goto(self.bid, 3, 0)
        --     end

        --     if canUnlock==true and tCfg.isLock<=0 then
        --         G_addSp(bkg, ccp(580, G_getH(bkg)*0.5-20), "newUI_gou.png", {anchorCcp=ccp(0.5,0.5), scale=1.2})
        --         G_addBtn(bkg, self.layerNum+1, ccp(G_SW*0.5, 20), getlocal("hcgc_cell_lock"), "newUI_btn3.png","newUI_btn3.png", unlockFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        --     elseif tCfg.isLock>0 then
        --         G_addSp(bkg, ccp(580, G_getH(bkg)*0.5-20), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=12, callFun=gotoFun, scale=1.2})
        --         G_addBtn(bkg, self.layerNum+1, ccp(G_SW*0.5, 20), getlocal("activity_heartOfIron_goto"), "newUI_btn3.png","newUI_btn3.png", gotoShipFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        --     else
        --         G_addSp(bkg, ccp(580, G_getH(bkg)*0.5-20), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=12, callFun=gotoFun, scale=1.2})
        --         G_addBtn(bkg, self.layerNum+1, ccp(G_SW*0.5, 20), getlocal("activity_heartOfIron_goto"), "newUI_btn3.png","newUI_btn3.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        --     end
        -- end

        -- if hCfg then
        --     lockFun2()
        -- else
            lockFun1()
        -- end

        self:refreshBuff()
        self:initTop(cell)
        self:initMidBtn(cell)
        self:initRes(cell)
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function makeTankCommon:initTop(cell)
    local sy=G_SH-160-18
    local tCfg=self.tCfgTb[self.sid2]
    local cfg=tCfg.cfg

    G_addSp(cell, ccp(G_SW*0.5, sy), "new_build_bkg6.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addLb(cell, ccp(G_SW*0.5, sy), getlocal(cfg.name), 20, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=G_ColorWhite})

    sy=sy-35
    G_addLb(cell, ccp(G_SW*0.5, sy), getlocal("schedule_ship_num",{tCfg.tankNum}), 20, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=G_colorBlue})
    self.shipNum = tCfg.tankNum
    
    local shipNode=CCNode:create()
    cell:addChild(shipNode)
    local addY=G_is5x(0, 35)
    local bx,by=320,333
    local ex1,ey1=274,418
    local ex2,ey2=556,205
    local waveEff1=G_addOneEff(shipNode, ccp(G_SW*0.5+(ex1-bx), addY+sy-160+(by-ey1)), 15, "newUI_boat_eff2_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1})
    local waveEff2=G_addOneEff(shipNode, ccp(G_SW*0.5+(ex2-bx), addY+sy-160+(by-ey2)), 15, "newUI_boat_eff3_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1, rotation=-30})
    local shipSp=G_addSp(shipNode, ccp(G_SW*0.5, addY+sy-160), cfg.iconBig, {anchorCcp=ccp(0.5,0.5), childNum=1})

    if cfg.sid == "10018" then
        shipSp:setPositionY(addY+sy-175)
    end

    local up=CCMoveBy:create(1,CCPointMake(0,2))
    local down=CCMoveBy:create(1,CCPointMake(0,-2))
    local seq=CCSequence:createWithTwoActions(up,down)
    shipNode:runAction(CCRepeatForever:create(seq))

    local function touchInfo()
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(cell,self.tankId,self.layerNum+1)
    end
    G_addBtn(cell, self.layerNum, ccp(G_SW-60, sy), "", "BtnInfor.png","BtnInfor_Down.png", touchInfo, {anchorCcp=ccp(0.5,0.5), touchNum=5})

    -- info
    local infoBkg=G_addSp(cell, ccp(G_SW, sy-G_is5x(250, 150)), "new_build_bkg5.png", {anchorCcp=ccp(1,0.5), opacity=0} )
    G_addSp(infoBkg, ccp(-52,0), "new_build_bkg5.png", {anchorCcp=ccp(1,0), scaleX=-1.2} )

    local ix=66
    local iy=22
    G_addSp(infoBkg, ccp(ix, iy), "pro_ship_life.png", {anchorCcp=ccp(0,0.5), scale=0.35})
    G_addLb(infoBkg, ccp(ix+40, iy), cfg.life, 20, {anchorCcp=ccp(0,0.5)})

    G_addSp(infoBkg, ccp(ix, iy+40), "pro_ship_attack.png", {anchorCcp=ccp(0,0.5), scale=0.35})
    G_addLb(infoBkg, ccp(ix+40, iy+40), cfg.attack, 20, {anchorCcp=ccp(0,0.5)})

    local typeStr = "pro_ship_attacktype_"..cfg.attackNum
    G_addSp(infoBkg, ccp(ix, iy+80), typeStr..".png", {anchorCcp=ccp(0,0.5), scale=0.35})
    G_addWrapLb(infoBkg, ccp(ix+40, iy+80), getlocal(typeStr), G_getLS(20,14), 156, {anchorCcp=ccp(0,0.5)})
end

function makeTankCommon:initMidBtn(cell, sy2)
    local function clkFun(tag)
        self.sid1=tag
        self:refreshUI()
    end

    local sy=460
    for i=1,4 do
        local btnStr=self.sid1==i and "newUI_boatBtn"..i..".png" or "newUI_boatBtn"..i..i..".png"
        local btnY=self.sid1==i and sy or sy-10
        G_addBtn(cell, self.layerNum, ccp(60+G_SW*0.2*i-i*25, btnY), "", btnStr, btnStr, clkFun, {anchorCcp=ccp(0.5,0), touchNum=5, tag=i})
    end
end

function makeTankCommon:eventHandlerBtns(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return #self.tCfgTb
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(130,70)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function clkFun()
            if self.tvBtn:getScrollEnable()==true and self.tvBtn:getIsScrolled()==false then
                self.sid2=idx+1
                self:refreshUI()
            end
        end
        local cfg=self.tCfgTb[idx+1].cfg
        local btnStr = "newUI_s"..cfg.level..".png"
        if cfg.sid == "10008" or cfg.sid == "10018" or cfg.sid == "10028" or cfg.sid == "10038" then
            btnStr = "newUI_s9.png"
        end
        local shipBtn=G_addSp(cell, ccp(0,0), btnStr, {anchorCcp=ccp(0,0), tag=idx, layerNum=self.layerNum, touchNum=2, callFun=clkFun})
        G_addSp(shipBtn, ccp(G_getW(shipBtn)*0.5, G_getH(shipBtn)*0.5), cfg.iconBig, {anchorCcp=ccp(0.5,0.5), scale=0.3})

        if self.sid2==idx+1 then
            G_addSp(shipBtn, G_getC(shipBtn), "newUI_boatSelect.png", {anchorCcp=ccp(0.5,0.5), tag=336})
        end
        
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function makeTankCommon:updateUI()
    self:refreshUI()
end

function makeTankCommon:refreshUI()
    self.tv:reloadData()
    local recordPoint=self.tvBtn:getRecordPoint()
    self.tvBtn:reloadData()
    self.tvBtn:recoverToRecordPoint(recordPoint)
end

function makeTankCommon:getQuickGem()
    local makeNum=math.floor(tonumber(self.slider:getValue()))
    local costResGem=self:getCostNum()
    local makeTime=self:getMakeTime(self.speedBuff, makeNum)
    local costTimeGem = TimeToGems(makeTime)

    return costResGem+costTimeGem
end

function makeTankCommon:getCostNum()
    local costNum=0
    for k,v in pairs(self.resBtnTb) do
        local hasNum=v[2]
        local needNum=v[5] or v[3]
        local isProp = v[7]
        local pid=v[6]
        if pid then
            if isProp == true then
                needNum =  v[3]*self.makeNum
            end
            costNum=costNum+G_getQuickGem(pid, needNum-hasNum)
        end
    end
    return costNum
end

function makeTankCommon:initRes(cell, sy2)
    self.resBtnTb={}
    local sy=320
    G_addSp(cell, ccp(G_SW*0.5, sy), "new_build_bkg4.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addLb(cell, ccp(G_SW*0.5, sy+2), getlocal("newUI_tankFactory_lb1"), 22, {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- res
    sy=sy-23
    local bkg=G_addScale9Sp(cell, ccp(0, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0,1)} )
    local needTb=self:getNeedRes()
    for k,v in pairs(needTb) do
        local sx=20+(k-1)%3*200
        local sy=G_getH(bkg)-math.ceil(k/3)*50+30

        if #needTb>6 and k>4 then
            sx=45+(k-4)*200-58*(k-4)
            sy=G_getH(bkg)-2*50+30
        end

        local iconSp=G_addSp(bkg, ccp(sx, sy), v.spName, {anchorCcp=ccp(0,0.5), childNum=2})
        iconSp:setScale(35/G_getW(iconSp))
        if v.spName=="item_xunzhang_new_1.png" then
            local iconBkg=G_addSp(bkg, ccp(sx, sy), "iconBg_blue.png", {anchorCcp=ccp(0,0.5), childNum=1})
            iconBkg:setScale(35/G_getW(iconSp))
        end
            
        local resLb,resLb2,num3
        local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
        local idxs=rTb[v.titleStr]
        if self.resBuff and idxs then
            resLb=G_addLb(bkg, ccp(sx+43, sy+9), "", 20, {anchorCcp=ccp(0,0.5), childNum=1})
            G_addSp(bkg, ccp(sx+43, sy+8), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=100/4, childNum=3})
            resLb2=G_addLb(bkg, ccp(sx+43, sy-9), "", 20, {anchorCcp=ccp(0,0.5)})

            local buffValue=1-self.resBuff[idxs]
            num3=v.num2*buffValue
        else
            resLb=G_addLb(bkg, ccp(sx+43, sy), "", 20, {anchorCcp=ccp(0,0.5)})
        end

        -- 道具的处理
        local isProp
        if idxs == nil then
            isProp = true

            -- 加个道具的点击处理
            if v.pInfo then
                local pFormat = FormatItem(v.pInfo)[1]
                local touchIcon = G_getItemIcon(pFormat, 100, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
                touchIcon:setTouchPriority(-(self.layerNum-1)*20-8)
                touchIcon:setAnchorPoint(ccp(0.5, 0.5))
                touchIcon:setPosition(getCenterPoint(iconSp))
                touchIcon:setOpacity(0)
                iconSp:addChild(touchIcon, 1)
            end
        end

        self.resBtnTb[k]={resLb, v.num1, v.num2, resLb2, num3, v.pid, isProp}
    end

    self:initSlider(cell)

    -- btn
    local bkg2=G_addScale9Sp(cell, ccp(0, 0), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 196), {anchorCcp=ccp(0,0)} )

    local btnLbY=30
    local btnX=G_SW*0.5
    if self:isGaizao()==false then
        local function quickMakeFun()
            local nums=math.floor(tonumber(self.slider:getValue()))
            local costNum=self:getQuickGem()
            local function callFun()
                local function serverUpgrade(fn,data)
                    if base:checkServerData(data)==true then
                        local award={}
                        award.o={}
                        award.o[1]={}
                        award.o[1]["a"..self.tankId]=nums
                        FormatItem2(award, nil, true)
                        self:refreshUI()

                        chapterTaskVoApi:addTaskProgressByType("jq6",nums,self.tankId)
                        G_sendGerEvent("e2003", nums)
                    end
                end

                if costNum>playerVoApi:getGems() then
                    local function buyGems()
                        vipVoApi:showRechargeDialog(self.layerNum+1)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24", {costNum}),nil,self.layerNum+1,nil,nil,buyGems,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
                else
                    socketHelper:troop_gemsdo(self.tankId, self.bid, nums, serverUpgrade)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("newUI_speed_lb31", {costNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
        local btnStr=self:isGaizao() and getlocal("newUI_tankFactory_lb3") or getlocal("newUI_tankFactory_lb2")
        local quickBtn=G_addBtn(cell, self.layerNum, ccp(G_SW*0.25,10), btnStr, "BtnRecharge.png", "BtnRecharge_Down.png", quickMakeFun, {anchorCcp=ccp(0.5,0), lbTag=101})
        local btnLb=tolua.cast(quickBtn:getChildByTag(101),"CCLabelTTF")
        btnLb:setPosition(G_getPx(btnLb), 50)
        self.costLb=G_addLb(cell, ccp(G_SW*0.25+5, btnLbY), self:getQuickGem(), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})
        G_addSp(cell, ccp(G_SW*0.25+5-G_getW(self.costLb)*0.5, btnLbY), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})

        btnX=G_SW*0.75
    end

    local function makeFun()
        local nums=math.floor(tonumber(self.slider:getValue()))
        local result,reson
        if self:isGaizao() then
            result,reson=tankVoApi:checkUpgradeResouceBeforeSendServer(self.bid,self.tankId,nums)
        else
            result,reson =tankVoApi:checkUpgradeBeforeSendServer(self.bid,self.tankId,nums)
        end
        local function doAddtanks()
            --成功添加
            local function serverUpgrade(fn,data)
                  if base:checkServerData(data)==true then

                        newGuidMgr:toNextAfterAddTanks()
                        
                        self.tabClkFun()
                        if mainUI and mainUI.m_mtRefresh ~= true then
                            mainUI.m_mtRefresh=true--刷新主线任务显示
                        end
                        G_sendGerEvent("e2003", nums)
                        self:refreshUI()
                  end
            end

            local function serverUpgrade2(fn,data)
                  if base:checkServerData(data)==true then
                        self.tabClkFun()
                        self:refreshUI()
                  end
            end
            if self:isGaizao() then
                socketHelper:upgradeTanks(self.bid,self.tankId,nums,serverUpgrade)
            else
                socketHelper:addTanks(self.bid,self.tankId,nums,serverUpgrade)
            end
        end

        --reson 1:金币不足 2:队列不足
        if result==true then
            doAddtanks()
        else
            if reson ==1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),28)
            elseif reson==2 then
                if(G_vipQueueOpen())then
                    vipVoApi:showQueueFullDialog(self:isGaizao() and 3 or 2,self.layerNum+1,doAddtanks,self.bid)
                else
                    if playerVoApi:getVipLevel()==9 then
                        textStr=getlocal("producedequeisfull2")
                    else
                        textStr=getlocal("producedequeisfull")
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),textStr,28)
                end
            elseif reson==3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("makeTank_lowFleet_prompt"),28)
            elseif reson==4 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newUI_speed_lb40"),28)
            end
        end
    end
    local btnStr=self:isGaizao() and getlocal("smelt") or getlocal("startProduce")
    local makeBtn=G_addBtn(cell, self.layerNum, ccp(btnX,10), btnStr, "BigBtnGreen.png", "BigBtnGreen_Down.png", makeFun, {anchorCcp=ccp(0.5,0), lbTag=101})
    local btnLb=tolua.cast(makeBtn:getChildByTag(101),"CCLabelTTF")
    btnLb:setPosition(G_getPx(btnLb), 50)
    
    btnX=btnX-12
    local makeTimeLb,makeTimeLb2
    if self.speedBuff and self.speedBuff > 0 then
        G_addSp(cell, ccp(btnX-62, btnLbY), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=1})
        makeTimeLb=G_addLb(cell, ccp(btnX-60, btnLbY), "", 20, {anchorCcp=ccp(0,0.5), childNum=2})

        G_addSp(cell, ccp(btnX-60, btnLbY-2), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=66/4, childNum=3})
        makeTimeLb2=G_addLb(cell, ccp(btnX+20, btnLbY), "", G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
    else
        G_addSp(cell, ccp(btnX, btnLbY), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=1})
        makeTimeLb=G_addLb(cell, ccp(btnX, btnLbY), "", 20, {anchorCcp=ccp(0,0.5), childNum=2})
    end
    self.makeTimeTb={makeTimeLb, makeTimeLb2, self.speedBuff}

    local function refreshFun()
        self:refreshUI()
    end
    local function useFun()
        G_showBuyResDialog(self.layerNum, "build", 9999999, refreshFun)
    end
    local maxNum=base.ulimit[1]
    local useNum=base.ulimit[2]
    local maxLb=G_addLb(cell, ccp(G_SW*0.5, 100), getlocal("make_ship_max_lb",{maxNum, useNum}), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addBtn(cell, self.layerNum, ccp(G_getPx(maxLb)+G_getW(maxLb)*0.5+5, G_getPy(maxLb)), "", "newUI_plusBtn.png", "newUI_plusBtn.png", useFun, {anchorCcp=ccp(0,0.5)})

    self:refreshsMakeNum(true)
end

function makeTankCommon:initSlider(cell)
    local function sliderTouch(handler,object)
        if self.slider then
            self:refreshsMakeNum()
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-2);
    slider:setIsSallow(true);
    slider:setMinimumValue(1);
    self.slider=slider

    local maxNum=self:getMaxNum()
    local sy=150

    local moveX = 140
    slider:setMaximumValue(maxNum)
    slider:setPosition(ccp(250+moveX,sy-3))
    slider:setTag(99)
    cell:addChild(slider,2)
  
    local function touchAdd()
        self.slider:setValue(self.slider:getValue()+1);
    end

    local function touchMinus()
        if self.slider:getValue()-1>0 then
            self.slider:setValue(slider:getValue()-1);
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(G_SW-180+moveX,sy))
    cell:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3);

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(40+moveX,sy))
    cell:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3);

    local lbBkg=G_addSp(cell, ccp(20,sy), "newUI_lbBkg.png", {anchorCcp=ccp(0,0.5), childNum=5})
    self.makeLb=G_addLb(lbBkg, G_getC(lbBkg), "", 22, {anchorCcp=ccp(0.5,0.5)})

    if newGuidMgr:isNewGuiding() == true then
        slider:setValue(100)
    else
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and taskCfg.type == "jq6" and taskCfg.index then
            local needNum = taskCfg.num[1] - chapterTaskVoApi:getTaskVoByIndex(taskCfg.index):getProgress()
            if needNum < 1 then
                needNum = 1
            end
            self.slider:setValue(math.min(needNum,maxNum))
        else
            slider:setValue(maxNum)
        end
    end
    
end

function makeTankCommon:getNeedRes()
    local reR1,reR2,reR3,reR4,reUpgradedTime
    if self:isGaizao()==true then
        reR1,reR2,reR3,reR4,reUpgradedTime = tankVoApi:getUpgradedTankResources(self.tankId)
    else
        reR1,reR2,reR3,reR4,reUpgradedTime = tankVoApi:getProduceTankResources(self.tankId)
    end
    local tb={
        {pid="r1", type=1,titleStr="metal",spName="newUI_resIcon_metal.png",num1=playerVoApi:getR1(),num2=tonumber(reR1)},
        {pid="r2", type=2,titleStr="oil",spName="newUI_resIcon_oil.png",num1=playerVoApi:getR2(),num2=tonumber(reR2)},
        {pid="r3", type=3,titleStr="silicon",spName="newUI_resIcon_silicon.png",num1=playerVoApi:getR3(),num2=tonumber(reR3)},
        {pid="r4", type=4,titleStr="uranium",spName="newUI_resIcon_uranium.png",num1=playerVoApi:getR4(),num2=tonumber(reR4)},
    }

    if self:isGaizao() then
        if tankCfg[self.tankId].upgradePropConsume~="" then
            for k, v in pairs(tankCfg[self.tankId].upgradePropConsume) do
                local pid1 = v[1]
                local nameStr1=propCfg[pid1].name
                local numStr1=v[2]

                local pInfo
                if pid1 then
                    pInfo = {p={}}
                    pInfo.p[pid1]=1
                end

                local tb1={pid=pid1,titleStr=nameStr1,spName=propCfg[pid1].icon,num1=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid1))),num2=tonumber(numStr1),pInfo=pInfo}
                table.insert(tb,tb1)
            end
        end

        local haveTankNum=tankVoApi:getTankCountByItemId(self.tankId-1)
        local tCfg=tankCfg[self.tankId-1]
        local tb3={titleStr=tCfg.name,spName=tCfg.icon,num1=haveTankNum,num2=1}
        table.insert(tb,tb3)
    else
        if tankCfg[self.tankId].propConsume~="" then
            local pid1 = tankCfg[self.tankId].propConsume[1][1]
            local pid2 = tankCfg[self.tankId].propConsume[2][1]
            local nameStr1=propCfg[pid1].name
            local numStr1=tankCfg[self.tankId].propConsume[1][2]
            local nameStr2=propCfg[pid2].name
            local numStr2=tankCfg[self.tankId].propConsume[2][2]

            local p1Info, p2Info
            if pid1 then
                p1Info = {p={}}
                p1Info.p[pid1]=1
            end
            if pid2 then
                p2Info = {p={}}
                p2Info.p[pid2]=1
            end

            local tb1={pid=pid1,titleStr=nameStr1,spName=propCfg[pid1].icon,num1=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid1))),num2=tonumber(numStr1),pInfo=p1Info}
            local tb2={pid=pid2,titleStr=nameStr2,spName=propCfg[pid2].icon,num1=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid2))),num2=tonumber(numStr2),pInfo=p2Info}
            table.insert(tb,tb1)
            table.insert(tb,tb2)
        end
    end

    return tb
end

function makeTankCommon:refreshsMakeNum(isGo)
    local makeNum=math.floor(tonumber(self.slider:getValue()))
    if self.makeNum==makeNum and makeNum>1 and isGo==nil then
        do return end
    end
    self.makeNum=makeNum

    for k,v in pairs(self.resBtnTb) do
        local str=FormatNumber(v[2]).."/"..FormatNumber(v[3]*makeNum)
        v[1]:setString(str)
        if v[2]>=v[3]*makeNum then
            v[1]:setColor(G_ColorEquipGreen)
        else
            v[1]:setColor(G_ColorRed)
        end

        if v[4] and v[5] then
            v[1]:setColor(G_ColorWhite)
            local str=FormatNumber(v[2]).."/"..FormatNumber(v[5]*makeNum)
            v[4]:setString(str)
            if v[2]>=v[5]*makeNum then
                v[4]:setColor(G_ColorEquipGreen)
            else
                v[4]:setColor(G_ColorRed)
            end
        end
    end

    local makeTime=0
    if self.makeTimeTb[1] then
        makeTime=self:getMakeTime(nil, makeNum)
        self.makeTimeTb[1]:setString(GetTimeStr(makeTime))

        if self.makeTimeTb[2] then
            makeTime=self:getMakeTime(self.makeTimeTb[3], makeNum)
            self.makeTimeTb[2]:setString(GetTimeStr(makeTime))
        end
    end

    if self.makeLb then
        self.makeLb:setString(makeNum)
        self.makeLb:setColor(makeNum>100 and G_ColorEquipGreen or G_ColorWhite)
    end

    if self.costLb then
        self.costLb:setString(self:getQuickGem())
    end
end

function makeTankCommon:tick()
    -- 如果造船加速的buff新增或移除，刷一下界面
    if self:refreshBuff() then
        self:refreshUI()
    end
end

function makeTankCommon:getMakeTime(buffNum, makeNum)
    local costTime=0
    if self.getTimeTb[self.tankId] and self.getTimeTb[self.tankId][buffNum or "nil"] then
        costTime=self.getTimeTb[self.tankId][buffNum or "nil"]*makeNum
    else
        local oneTime
        if self:isGaizao() then
            oneTime=tankVoApi:getTankUpgradeTime(self.tankId,self.bid,buffNum)
        else
            oneTime=tankVoApi:getProductTime(self.tankId,self.bid,buffNum)
        end
        if self.getTimeTb[self.tankId]==nil then
            self.getTimeTb[self.tankId]={}
        end
        self.getTimeTb[self.tankId][buffNum or "nil"]=oneTime
        costTime=oneTime*makeNum
    end
    return costTime
end

function makeTankCommon:isGaizao()
    return tonumber(self.bid)==13
end

function makeTankCommon:getMaxNum()
    local isMake=self:isGaizao()==false
    local maxNum=100

    local shipLv=tankCfg[self.tankId].level
    local buffNum1 = G_addBuff(isMake and "b19" or "b20") or 0
    --b58 5级以上战舰基础造船数量增加x（基础值+加成1+加成2+……）
    local buffNum2=G_addBuff(isMake and "b58" or "b60") or 0
    --b59 5级及以下战舰基础造船数量增加x（基础值+加成1+加成2+……）
    local buffNum3=G_addBuff(isMake and "b59" or "b61") or 0

    maxNum=maxNum+buffNum1
    if shipLv>5 then
        maxNum=maxNum+buffNum2
    else
        maxNum=maxNum+buffNum3
    end

    local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
    local needTb=self:getNeedRes()

    for k,v in pairs(needTb) do
        local idxs=rTb[v.titleStr]
        if self.resBuff and idxs then
            local buffValue=1-self.resBuff[idxs]
            num3=v.num2*buffValue
            maxNum=math.min(maxNum, v.num1/num3)
        else
            maxNum=math.min(maxNum, v.num1/v.num2)
        end
    end

    local curMaxNum=base.ulimit[1] or 0
    return math.max(1, curMaxNum+maxNum)
end

-- 根据建筑id判断用哪种buff，造船和该船的buff不一样
function makeTankCommon:refreshBuff()
    local speedBuff=nil
    local resBuff=nil

    -- 当前生产的船类型
    local shipType = tankCfg[self.tankId].type

    local scAddValueTb = strategyCenterVoApi:getAttributeValue(3) --战略中心"坦克制造速度增加百分比"技能加成
    local scAddValue = 0
    if scAddValueTb and scAddValueTb["tankSpeed"] and scAddValueTb["tankSpeed"].value then
        scAddValue = scAddValueTb["tankSpeed"].value
    end
    if self:isGaizao() then
        speedBuff=G_addBuff("b15") or 0

        local bf2 = G_addBuff("b100".."_"..shipType)
        -- if speedBuff then
            if bf2 then
                speedBuff = speedBuff + bf2
            end
            if scAddValue and scAddValue > 0 then
                speedBuff = speedBuff + scAddValue
            end
        -- elseif bf2 then
        --     speedBuff = bf2
        -- end

        
        -- 王者之争科技增加改造速度
        if kingBattleVoApi:isOpen() == true then
            local kbBuff = kingBattleVoApi:getTechValue("t217")
            if kbBuff > 0 then
                speedBuff = (speedBuff or 0) + kbBuff
            end
        end
        resBuff=G_addBuff("b14")
    else
        speedBuff=G_addBuff("b3") or 0

        local bf22 = G_addBuff("b101".."_"..shipType)
        -- if speedBuff then
            if bf22 then
                speedBuff = speedBuff + bf22
            end
            if scAddValue and scAddValue > 0 then
                speedBuff = speedBuff + scAddValue
            end
        -- elseif bf22 then
        --     speedBuff = bf22
        -- end

        -- 王者之争科技增加造船速度
        if kingBattleVoApi:isOpen() == true then
            local kbBuff = kingBattleVoApi:getTechValue("t209")
            if kbBuff > 0 then
                speedBuff = (speedBuff or 0) + kbBuff
            end
        end
        resBuff=G_addBuff("b6")
    end
    local needRefresh=self.speedBuff~=speedBuff and self.resBuff~=resBuff
    self.speedBuff=speedBuff
    self.resBuff=resBuff
    return needRefresh
end

function makeTankCommon:dispose()
    self.speedBuff=nil
    self.resBuff=nil
    self.resBtnTb={}
    self.makeTimeTb={}
    self.makeNum=0
    self.sid1=1
    self.sid2=1
    self.getTimeTb={}
    self.costLb=nil

    G_rp("boatImage/newUI2/newUI_build")
    G_rp("boatImage/newUI2/newUI_tankFactory")
    G_rp("boatImage/newUI2/newUI_tankFactoryEff", 1)

    if hcgcVoApi:isOpen()==true then

        if self.bid==11 and hcgcVoApi:getCurTask1Idx()==7 then  
            G_setCache("hcgc_task_guid5", "true")
            hcgcGuide:toNextStep(5, 1, "hcgc_task_guid5")
        end
    end
end
