

-- 合成工厂
hcgcDialog=commonDialog:new()

function hcgcDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=nil
    nc.dragSp=nil

    nc.dragBkg=nil
    nc.dragId=nil
    nc.touch=nil
    nc.touchRect=nil
    nc.moveState=-1 --  -1没有移动是点击 0正常 1没有位置放 2超框移除
    nc.canTouch=true
    nc.canTick=false
    nc.reqIdx=1
    nc.tickCount=0

    G_ap("public/hcgc/hggc_icon")
    G_ap("public/towerDefence/tdSelectChapter", 1, true)
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")

    return nc
end

function hcgcDialog:dispose()
    hcgcVoApi:sendCacheData(true)
    self.btnBkg=nil
    self.bagSpBkg=nil
    if self.lingtEff then
        self.lingtEff:stopAllActions()
        self.lingtEff:removeFromParentAndCleanup(true)
        self.lingtEff=nil
    end
    self.canTick=false
    hcgcVoApi:clearCellSp()
    -- eventDispatcher:removeEventListener("event.hcgc.updateCell",self.ucFun)
    G_rp("public/hcgc/hggc_icon")
    G_rp("public/towerDefence/tdSelectChapter", 1)
    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")

    PlayBackGroundEffect(audioCfg.backGround)

end

function hcgcDialog:initTableView()
    SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
    G_addSp(self.bgLayer, ccp(0,G_SH), "hggc_bkg.jpg", {anchorCcp=ccp(0,1), childNum=1})
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.closeBtnItem:setVisible(false)
    self.titleLabel:setPosition(9999,9)
    self.bgLayer:setOpacity(0)
    local function closeHandler()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH), "", "td_sel_ui_closeBtn1.png", "td_sel_ui_closeBtn2.png", closeHandler, {anchorCcp=ccp(1,1), childNum=10})

    self.allChildNum=hcgcVoApi:getAllChildNum() --格子的层级上限

    self:initTop()
    self:updateCellInfoPanel()
    self:initDragCell()
    self:initBtnList()

    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkEnterHc then
        newGuidMgr:checkEnterHc()
        self:startGuid1()
    else
        self:checkGuid()
    end

    local function xxxFun(cInfo, isRefresh)
        self:updateCellInfoPanel(cInfo, isRefresh)
    end
    hcgcVoApi:setUpdateCurSpFun(xxxFun)

    if newGuidMgr:isNewGuiding()==true then
        local function closeBtnHandler()
            local function callBack()
                local function skipServerHandler(fn, data)
                    if base:checkServerData(data) == true then
                        if self.guidArrowSp then
                            self.guidArrowSp:stopAllActions()
                            self.guidArrowSp:removeFromParentAndCleanup(true)
                            self.guidArrowSp=nil
                        end
                        if self.guidMaskSp then
                            self.guidMaskSp:removeFromParentAndCleanup(true)
                            self.guidMaskSp=nil
                        end
                        if self.guidArrowSp_clk then
                            self.guidArrowSp_clk:stopAllActions()
                            self.guidArrowSp_clk:removeFromParentAndCleanup(true)
                            self.guidArrowSp_clk=nil
                        end
                        if self.skipBtn then
                            self.skipBtn:removeFromParentAndCleanup(true)
                            self.skipBtn=nil
                        end
                        self.clkCidTb=nil
                        newGuidMgr:endNewGuid()
                        self:initBtnList()
                    end
                end
                socketHelper:skipNewGuid(skipServerHandler)
            end
            
            local function cancleCallBack()
                
            end
            PlayEffect(audioCfg.mouseClick)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), getlocal("guide_skip_prompt"), nil, 100, nil, nil, cancleCallBack)
        end
        self.skipBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 200), getlocal("newGuide3_btn_skip"), "newUI_btn2.png", "newUI_btn2.png", closeBtnHandler, {childNum=9999999, anchorCcp=ccp(0.5,0.5),touchNum=22})
    end
    
    self.canTick=true

    hcgcVoApi:checkDelCell()
end

function hcgcDialog:initTop()
    local titleBkg=G_addScale9Sp(self.bgLayer, ccp(0,G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,1)} )
    local sy=G_getH(titleBkg)*0.5

    local function updateUI()
        self:updateTopUI()
    end

    local function buyGem()
        local function gotoChargeFun()
            G_goToDialog("gb",self.layerNum,true)
        end
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("hcgc_main_title_tips_gotoCharge") , nil, self.layerNum + 1)
    end
    local sx=5
    local gemsp=G_addSp(titleBkg, ccp(sx,sy), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1.3, childNum=3})
    sx=sx+G_getW(gemsp)+5
    self.gemLb=G_addLb(titleBkg, ccp(sx,sy), FormatNumber(playerVoApi:getGems()), 18, {anchorCcp=ccp(0,0.5), childNum=3})
    G_addSp(titleBkg, ccp(sx+G_getW(self.gemLb)*0.5,sy), "hcgc_numBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    sx=sx+56
    local plusSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_plus.png", {anchorCcp=ccp(0,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=buyGem})
    sx=sx+G_getW(plusSp)+15

    local function buyRes()
        hcgcVoApi:showBuySp2Panel(self.layerNum, updateUI)
    end
    local resSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_icon_sp2.png", {anchorCcp=ccp(0,0.5), scale=0.5, childNum=3})
    sx=sx+G_getW(resSp)*0.5
    self.resLb=G_addLb(titleBkg, ccp(sx,sy), FormatNumber(hcgcVoApi:getSp2Num()), 18, {anchorCcp=ccp(0,0.5), childNum=3})
    G_addSp(titleBkg, ccp(sx+G_getW(self.resLb)*0.5,sy), "hcgc_numBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    sx=sx+66
    local plusSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_plus.png", {anchorCcp=ccp(0,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=buyRes})
    sx=sx+G_getW(plusSp)+10

    local function buyEnergy()
        if hcgcVoApi:getBuyEneryNum()>=mergeFactoryCfg.buyEnergyLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_title_tips_buyEnery2"),30)
        else
            hcgcVoApi:showBuyEneryPanel(self.layerNum, updateUI)
        end
    end
    local enerySp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_icon_sp1.png", {anchorCcp=ccp(0,0.5), scale=0.5, childNum=3})
    sx=sx+G_getW(enerySp)*0.5-6
    self.eneryLb=G_addLb(titleBkg, ccp(sx,sy), hcgcVoApi:getEneryNum(), 20, {anchorCcp=ccp(0,0.5), childNum=3})
    G_addSp(titleBkg, ccp(sx+G_getW(self.eneryLb)*0.5,sy), "hcgc_numBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    sx=sx+96
    local plusSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_plus.png", {anchorCcp=ccp(0,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=buyEnergy})
    

    local function infofun()
       hcgcVoApi:showInfoPanel(self.layerNum)
    end
    G_addBtn(titleBkg, self.layerNum, ccp(G_SW-140, sy), "", "hcgc_infoBtn.png","hcgc_infoBtn.png", infofun, {anchorCcp=ccp(0.5,0.5)})
end

function hcgcDialog:updateTaskIcon( ... )
    local state1,state2=hcgcVoApi:taskHasDraw()
    if (state1 or state2) and self.taskBtn and self.taskTipsSp==nil then
        self.taskTipsSp=G_addSp(self.taskBtn, ccp(G_getW(self.taskBtn)-15, G_getH(self.taskBtn)-15), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif state1==false and state2==false and self.taskTipsSp then
        self.taskTipsSp:removeFromParentAndCleanup(true)
        self.taskTipsSp=nil
    end
end

function hcgcDialog:updateShopIcon( ... )
    local isShow=hcgcVoApi:getShopIcon()
    if isShow and self.shopBtn and self.shopTipsSp==nil then
        self.shopTipsSp=G_addSp(self.shopBtn, ccp(G_getW(self.shopBtn)-15, G_getH(self.shopBtn)-15), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif isShow==false and self.shopTipsSp then
        self.shopTipsSp:removeFromParentAndCleanup(true)
        self.shopTipsSp=nil
    end
end

function hcgcDialog:tick()
    if self.canTick==false then
        do return end
    end
    if hcgcVoApi:getFullStep()==nil then
        self:checkGuid2()
    end
    self:updateTopUI()
    self:updateTaskIcon()
    self:updateShopIcon()

    local bagTb2=hcgcVoApi:getBag2()
    if bagTb2[1]==nil and self.bagSp~=nil then
        self:addBag2Icon()
    elseif bagTb2[1]~=nil and self.bagSp==nil then
        self:addBag2Icon()
    end
    
    
    local curEneryNum=hcgcVoApi:getEneryNum()
    local maxEneryNum=mergeFactoryCfg.energyStore
    local eneryCdNum=mergeFactoryCfg.energyCd

    -- 如果时间大于恢复时间
    local lTime=base.serverTime-hcgcVoApi:getEneryTime()
    if lTime>=eneryCdNum then
        local addNum=math.floor(lTime/eneryCdNum)
        if curEneryNum+addNum>=mergeFactoryCfg.energyStore then
            -- hcgcVoApi:setEneryNum(mergeFactoryCfg.energyStore) --添加体力
        else
            hcgcVoApi:setEneryNum(curEneryNum+addNum) --添加体力
        end
        lTime=lTime%eneryCdNum
        hcgcVoApi:setEneryTime(base.serverTime-lTime) --计算新的起始时间
    end

    local curEneryNum=hcgcVoApi:getEneryNum()
    if curEneryNum<maxEneryNum then
        local timeStr=GetTimeStrForFleetSlot2(eneryCdNum-lTime)
        if self.eneryTimeLb==nil then
            local parent=self.eneryLb:getParent()
            local posTb=ccp(G_getPx(self.eneryLb)+G_getW(self.eneryLb)+10, G_getPy(self.eneryLb))
            self.eneryTimeLb=G_addLb(parent, posTb, timeStr, 14, {anchorCcp=ccp(0,0.5)})
            self.eneryTimeLb:setColor(ccc3(255,225,90))
        else
            self.eneryTimeLb:setString(timeStr)
        end
    else
        if self.eneryTimeLb then
            self.eneryTimeLb:removeFromParentAndCleanup(true)
            self.eneryTimeLb=nil
        end
    end

    -- 定时保存数据
    if self.reqIdx==10 then
        hcgcVoApi:sendCacheData(true)
        self.reqIdx=1
    else
        self.reqIdx=self.reqIdx+1
    end

    local cellTb=hcgcVoApi:getCellList()
    for k,v in pairs(cellTb) do
        -- 所有宝箱类如果未到积累上限，走计时恢复
        -- print("box....", v.pid, v.boxInfo and v.boxInfo.canGetNum)
        local cfg=mergeFactoryCfg.mergeProp[v.pid]
        if v.boxInfo and v.boxInfo.maxGetNum and v.boxInfo.canGetNum<v.boxInfo.maxGetNum then
            if v.boxInfo.curCd==nil then
                v.boxInfo.curCd=cfg.productCd[v.boxInfo.getNum] --产出次级产物cd
                v.boxInfo.curAdd=cfg.productAdd[v.boxInfo.getNum]
            end
            v.boxInfo.curCd=v.boxInfo.curCd-1
            print("box....pid,cd", v.pid, v.boxInfo.curCd)
            if v.boxInfo.curCd<1 then
                v.boxInfo.canGetNum=math.min(v.boxInfo.canGetNum+v.boxInfo.curAdd, v.boxInfo.maxGetNum)
                v.boxInfo.getNum=v.boxInfo.getNum+1 --当前第几次收获

                if v.boxInfo.getNum>#cfg.productCd then
                    v.boxInfo.getNum=1
                end

                if v.boxInfo.canGetNum<v.boxInfo.maxGetNum then
                    v.boxInfo.curCd=cfg.productCd[v.boxInfo.getNum] --产出次级产物cd
                    v.boxInfo.curAdd=cfg.productAdd[v.boxInfo.getNum]
                else
                    v.boxInfo.curCd=nil
                    v.boxInfo.curAdd=0
                end
            end

            if v.boxInfo.curCd then
                if v.boxInfo.clockSp==nil then
                    v.boxInfo.clockSp=G_addSp(v.dragSp, ccp(72,72), "hcgc_clock_1.png", {anchorCcp=ccp(0.5,0.5)} )
                else
                    local maxCd=cfg.productCd[v.boxInfo.getNum]
                    local pix=math.floor(v.boxInfo.curCd/maxCd*18)
                    v.boxInfo.clockSp:initWithSpriteFrameName("hcgc_clock_"..(19-pix)..".png")
                end

                local oldVis=v.boxInfo.clockSp:isVisible()
                local newVis=v.boxInfo.canGetNum<1
                v.boxInfo.clockSp:setVisible(newVis)
                -- 有东西了，显示特效
                if oldVis~=newVis then
                    hcgcVoApi:checkEff(cInfo)
                end
            end
        elseif v.boxInfo and v.boxInfo.clockSp then
            v.boxInfo.curCd=nil
            v.boxInfo.curAdd=0
            v.boxInfo.clockSp:removeFromParentAndCleanup(true)
            v.boxInfo.clockSp=nil
        end

        hcgcVoApi:checkEff(v)
    end

    self.tickCount=self.tickCount+1

    if self.tickCount>3 then
        self.tickCount=0
        hcgcVoApi:findCanHcEff()
    end

    -- local state1,state2=hcgcVoApi:taskHasDraw()
    -- local curIdx=hcgcVoApi:getCurTask1Idx()
    
    -- if curIdx==6 and state1==true and G_getCache("hcgc_task_guid4")~="false" and self.guidTick==nil then
    --     self.guidTick=false
    --     G_setCache("hcgc_task_guid4", "true")
    --     hcgcGuide:toNextStep(4, 1, "hcgc_task_guid4")
    -- end
end

-- 当前点击框
function hcgcDialog:updateCurSp(cInfo)
    if cInfo and cInfo.pid then
        local cw=hcgcVoApi:getDragCellW()
        if self.curSp==nil then
            self.curSp=G_addSp(self.dragBkg, ccp(cInfo.cx, cInfo.cy), "hcgc_cur.png", {anchorCcp=ccp(0.5,0.5), childNum=hcgcVoApi:getAllChildNum()+1})
            G_addSp(self.curSp, ccp(0,0), "hcgc_cur2.png", {anchorCcp=ccp(0,0), tag=999})
        else
            self.curSp:setPosition(cInfo.cx, cInfo.cy)
        end
        self.curSp:stopAllActions()
        if mergeFactoryCfg.mergeProp[cInfo.pid].upPid==nil then
            tolua.cast(self.curSp:getChildByTag(999),"CCSprite"):setOpacity(255)
            -- self.curSp:initWithSpriteFrameName("hcgc_cur2.png")
        else
            -- self.curSp:initWithSpriteFrameName("hcgc_cur.png")
            tolua.cast(self.curSp:getChildByTag(999),"CCSprite"):setOpacity(0)
            local fade1 = CCFadeTo:create(1,180)
            local fade2 = CCFadeTo:create(1,255)
            local seq = CCSequence:createWithTwoActions(fade1,fade2)
            local repeatEver = CCRepeatForever:create(seq)
            self.curSp:runAction(repeatEver)
        end
        if cInfo.pid and cInfo.dragSp then
            hcgcVoApi:eff_select_huXi(cInfo, self.curSp)
        end
    else
        if self.curSp then
            self.curSp:setPosition(9999,999)
        end
    end
end

function hcgcDialog:updateCellInfoPanel(cInfo, isRefresh)
    self:updateCurSp(cInfo)
    if cInfo and self.showCellInfoCId==cInfo.cId and isRefresh==nil then
        do return end
    end
    local function removeFun()
        self.showCellInfoCId=nil
        if self.titleBkg then
            self.titleBkg:stopAllActions()
            self.titleBkg:removeFromParentAndCleanup(true)
            self.titleBkg=nil
        end
    end
    removeFun()

    self.titleBkg=G_addScale9Sp(self.bgLayer, ccp(20,G_SH-G_is5x(80,50)), "hggc_descBkg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW-40,120), {anchorCcp=ccp(0,1), childNum=10} )

    if cInfo==nil or cInfo.pid==nil then
        G_addWrapLb(self.titleBkg, ccp(10, G_getH(self.titleBkg)*0.5), getlocal("hcgc_main_top_desc"), 22, G_getW(self.titleBkg)-20, {anchorCcp=ccp(0,0.5), fColor=G_tabTitleColorSelected})
        do return end
    end
    self.showCellInfoCId=cInfo.cId
    local bw=G_getW(self.titleBkg)
    local bh=G_getH(self.titleBkg)
    local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]
    local lvStr=getlocal("hcgc_item_name_"..cInfo.pid)..G_LV()..cfg.lv
    local nameLb=G_addLb(self.titleBkg, ccp(10,G_getH(self.titleBkg)-15), lvStr, 20, {anchorCcp=ccp(0,1)})

    local lbW=400
    if cInfo.boxInfo and cInfo.boxInfo.canGetNum<1 and cInfo.boxInfo.curCd then
        lbW=300
    end
    G_addWrapLb(self.titleBkg, ccp(10, G_getH(self.titleBkg)*0.36), getlocal("hcgc_item_desc_"..cInfo.pid), G_getLS(20,16), lbW,{anchorCcp=ccp(0,0.5), fColor=G_tabTitleColorSelected})

    local function unLockCallFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.mergefactory~=nil then
                    hcgcVoApi:refreshData(sData.data.mergefactory)

                    -- if cfg.cleanCost then
                    --     local diffGems = playerVoApi:getGems()-cfg.cleanCost
                    --     playerVoApi:setValue("gems",diffGems)
                    -- end
                    hcgcVoApi:unLockCell(cInfo)
                    self:updateCellInfoPanel(cInfo, true)
                end
            end
        end
        socketHelper:mergefactory_unLock(cfg.cleanCost, cInfo.pid, onRequestEnd)
    end
    local function infofun()
        hcgcVoApi:showCellInfoPanel(self.layerNum, cInfo.pid)

        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr:checkIs71() then
            newGuidMgr:toNextStep()
        end
    end
    G_addBtn(self.titleBkg, self.layerNum, ccp(bw-30, bh-30), "", "new_info_btn.png","new_info_btn_down.png", infofun, {anchorCcp=ccp(0.5,0.5)})

    local function sellFun()
        local function sureFun()
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data.mergefactory~=nil then
                        hcgcVoApi:refreshData(sData.data.mergefactory)

                        PlayEffect(audioCfg.hcgc_sell)
                        hcgcVoApi:clearCell(cInfo)
                        self:updateCellInfoPanel(cInfo, true)

                        local award={}
                        award.merge={}
                        award.merge[1]={}
                        award.merge[1]["sp2"]=cfg.sellGet
                        FormatItem2(award, nil, true)
                    end
                end
            end
            socketHelper:mergefactory_sell(cInfo.pid, onRequestEnd)
        end
        local tipStr=getlocal("hcgc_cell_info_tips_remove", {cfg.sellGet})
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFun, getlocal("dialog_title_prompt"), tipStr , nil, self.layerNum + 1)
    end
    local function unLockFun()
        local costNum=cfg.cleanCost
        local tipStr=getlocal("hcgc_cell_info_tips_unlock", {costNum})
        G_checkGem(costNum,tipStr,self.layerNum,unLockCallFun)
    end
    local function speedFun()
        if cInfo.boxInfo and cInfo.boxInfo.curCd and cInfo.boxInfo.canGetNum<cInfo.boxInfo.maxGetNum then
            local needTime=cInfo.boxInfo.curCd
            local costNum=math.ceil(needTime/cfg.speedUpCost[1])*cfg.speedUpCost[2]
            local function sureSpeedFun()
                -- 所有宝箱类如果未到积累上限，走计时恢复
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data.mergefactory~=nil then
                            hcgcVoApi:refreshData(sData.data.mergefactory)

                            -- local diffGems = playerVoApi:getGems()-costNum
                            -- playerVoApi:setValue("gems",diffGems)

                            -- print("dsljfdlsjdflsf", costNum, diffGems)

                            local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]
                            cInfo.boxInfo.canGetNum=math.min(cInfo.boxInfo.canGetNum+cInfo.boxInfo.curAdd, cInfo.boxInfo.maxGetNum)
                            cInfo.boxInfo.getNum=cInfo.boxInfo.getNum+1 --当前第几次收获

                            if cInfo.boxInfo.getNum>#cfg.productCd then
                                cInfo.boxInfo.getNum=1
                            end
                            cInfo.boxInfo.curCd=nil
                            cInfo.boxInfo.curAdd=0
                            self:updateCellInfoPanel(cInfo, true)
                        end

                    end
                end
                socketHelper:mergefactory_speed(costNum, cInfo.pid, onRequestEnd)
            end

            local tipStr=getlocal("hcgc_qs_speed_cd", {costNum})
            G_checkGem(costNum,tipStr,self.layerNum,sureSpeedFun)
        end
    end
    local btnX=G_SW-120
    local btnY=5
    local lbY=42

    if cfg.sellGet and cInfo.state==1 then
        -- 卖出可得到货币
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "hcgc_icon_sp2.png", {anchorCcp=ccp(1,0), scale=0.5})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), cfg.sellGet, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_sell"), "newUI_btn2.png","newUI_btn2.png", sellFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        btnX=btnX-150
    end
    if cfg.cleanCost and cInfo.state==2 then
        -- 若为锁定状态，清除锁定状态需要消耗的钻石
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), cfg.cleanCost, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_unlock"), "newUI_btn1.png","newUI_btn1.png", unLockFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        btnX=btnX-150
    end
    if cInfo.boxInfo and cInfo.boxInfo.canGetNum<1 and cInfo.boxInfo.curCd then
        -- 加速消耗钻石
        local needTime=cInfo.boxInfo.curCd
        local costNum=math.ceil(needTime/cfg.speedUpCost[1])*cfg.speedUpCost[2]
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), costNum, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_speed"), "newUI_btn1.png","newUI_btn1.png", speedFun, {anchorCcp=ccp(0.5,0), scale=0.8})
    end

--     sellGet=卖出可得到货币；
-- cleanCost=若为锁定状态，清除锁定状态需要消耗的钻石；
-- speedUpCost=加速消耗钻石，形如{x,y}：x表示加速单位时间（以秒计算），y表示每单位时间消耗钻石数。如{60,1}表示每60秒加速时间=1钻石，每60秒刷新一次消耗钻石数量；sellGet=卖出可得到货币；

end

function hcgcDialog:updateTopUI()
    self.gemLb:setString(FormatNumber(playerVoApi:getGems()))
    self.resLb:setString(FormatNumber(hcgcVoApi:getSp2Num()))
    self.eneryLb:setString(hcgcVoApi:getEneryNum())
end

function hcgcDialog:initDragCell()
    local bkgX,bkgY,bkgW,bkgH,cellW=hcgcVoApi:getDragCellData(sid)
    local cellH=cellW

    -- skill
    local bkg=G_addScale9Sp(self.bgLayer, ccp(bkgX-4, bkgY+4), "hggc_cellBkg.png", CCRect(1, 1, 2, 2), CCSizeMake(bkgW+8, bkgH+8), {anchorCcp=ccp(0,1)} )
    hcgcVoApi:setCellShowBkg(bkg)
    
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    local dragLayer=CCLayer:create()
    dragLayer:setPosition(bkgX, bkgY)
    dragLayer:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(dragLayer,6)
    dragLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    dragLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    dragLayer:setTouchEnabled(true)
    self.dragLayer=dragLayer

    self.touchRect=CCRect(bkgX, bkgY-bkgH, bkgW, bkgH)

    self.dragBkg=G_addScale9Sp(dragLayer, ccp(0,0), "hggc_cellBkg.png", CCRect(1, 1, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,1), opacity=0} )
    for i=1,bkgH/cellH do
        for j=1,bkgW/cellW do
            local cellId=(i-1)*(bkgW/cellW)+j
            local pos=ccp(j*cellW-cellW, i*cellH-cellH)
            local cellSp=G_addSp(self.dragBkg, pos, "hggc_cellBkg2.png", {anchorCcp=ccp(0,0), opacity=cellId%2==0 and 255 or 0, tag=100000+cellId})
            -- G_addLb(cellSp, G_getC(cellSp), cellId, 50, {anchorCcp=ccp(0.5,0.5), childNum=10000})
        end
    end

    hcgcVoApi:initDragCell(self.dragBkg)
    hcgcVoApi:refreshCellBkg()
end

function hcgcDialog:getDragSp(x, y)
    local dragId,dragInfo=hcgcVoApi:getDragInfo(x,y)

    local dragSp
    if dragInfo then
        dragSp=tolua.cast(self.dragBkg:getChildByTag(dragId),"CCSprite")
    end
    return dragId,dragSp
end

function hcgcDialog:touchEvent(fn,x,y,touch)
    
    if self.canTouch==false then
        do return end
    end
    self.tickCount=0
    if fn=="began" then
        if self.touch~=nil then -- or self.touchRect:containsPoint(ccp(x,y))==false
            return 0
        end

        local dragId,tIcon = self:getDragSp(x,y)

        if tIcon==nil or dragId==nil then
            return 0
        end

        if hcgcVoApi:cellIsHide(dragId)==true then
            do return end
        end

        print("began..xxx.", self.clkCidTb and self.clkCidTb[1], dragId)
        if self.clkCidTb~=nil and dragId~=self.clkCidTb[1] then
            do return end
        end

        self.touchedIcon=tIcon
        self.dragBkg:reorderChild(self.touchedIcon,self.allChildNum+1)
        self.dragId=dragId

        self.touch=touch
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        
        return 1
    elseif fn=="moved" then
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        -- moveDisPos.x=math.floor(moveDisPos.x/cellW+0.5)*cellW
        -- moveDisPos.y=math.floor(moveDisPos.y/cellW+0.5)*cellW

        local info=hcgcVoApi:getCellList()[self.dragId]
        if self.touchedIcon==nil or tolua.cast(self.touchedIcon, "CCSprite")==nil or info.state==nil or info.state~=1 or (moveDisPos.x==0 and moveDisPos.y==0) or newGuidMgr:isInCLKStep()==true then
            do return end
        end

        if self.curSp then
            self.curSp:setPosition(9999,9999)
        end

        self.moveState=1
        local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))
        self.touchedIcon:setPosition(tmpPos)
        self.firstOldPos=ccpAdd(self.firstOldPos, ccp(moveDisPos.x,moveDisPos.y))

        print("move......", self.moveState)

        if self.lingtEff==nil then
            self.lingtEff=G_addOneEff(self.dragBkg, tmpPos, 10, "hcgc_eff_c", {anchorCcp=ccp(0.5,0.5), isblend=false})
        end

        if self.bagBtnRect and curPos.x>self.bagBtnRect.x and curPos.y>self.bagBtnRect.y and curPos.x<self.bagBtnRect.x+self.bagBtnRect.w and curPos.y<self.bagBtnRect.y+self.bagBtnRect.h then
            if self.clkCidTb==nil then
               -- bag
               local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=hcgcVoApi:getDragCellData()
               self.lingtEff:setPosition(ccp(bkgX+self.bagBtnRect.x, self.bagBtnRect.y+self.bagBtnRect.h*0.5-(bkgY-bkgH)))
            end
        elseif hcgcVoApi:canHC2(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), self.clkCidTb) then
            -- hc
            local cid, hNum, lNum=hcgcVoApi:getCidByPos(ccp(curPos.x,curPos.y))
            local oldCell=hcgcVoApi:getCellList()[cid]
            self.lingtEff:setPosition(ccp(oldCell.cx, oldCell.cy))
        else
            self.lingtEff:setPosition(ccp(9999,0))
        end

    elseif fn=="ended" then
        print("ended......", self.moveState)
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.lingtEff then
            self.lingtEff:setPosition(ccp(9999,0))
        end
        if self.moveState==-1 then
            if self.clkCidTb==nil then
                local idx,cInfo=hcgcVoApi:getDragInfo(curPos.x, curPos.y)
                if idx and cInfo and cInfo.pid and cInfo.state~=3 then
                    if cInfo.state==1 then
                        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr:checkIs69() then
                            newGuidMgr:toNextStep()
                        end
                        if newGuidMgr:isNewGuiding()==true or self.showCellInfoCId~=nil and self.showCellInfoCId==cInfo.cId then
                            self:clkCell(cInfo)
                        else
                            self:updateCellInfoPanel(cInfo)
                        end
                    else
                        self:updateCellInfoPanel(cInfo)
                    end
                end
            end
        elseif self.bagBtnRect and curPos.x>self.bagBtnRect.x and curPos.y>self.bagBtnRect.y and curPos.x<self.bagBtnRect.x+self.bagBtnRect.w and curPos.y<self.bagBtnRect.y+self.bagBtnRect.h then
            if self.clkCidTb==nil then
                if hcgcVoApi:getFullStep()==1 then
                    -- self:fullGuid2()
                    hcgcGuide:toNextStep(7, 2, "hcgc_task_guid7")
                end
               print("bag....")
                hcgcVoApi:pushBag(self.dragId) 
            end
        else
            print("sdljfldsfj", self.dragId)
            local function callFun( ... )
                self:guidNext()
            end
            self:updateCellInfoPanel(cInfo, true)
            -- hcgcVoApi:checkMove(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), self.clkCidTb, callFun)
            local ctb=self.clkCidTb
            -- if hcgcVoApi:getFullStep()==1 then
            --     ctb={0,25}
            -- end
            hcgcVoApi:checkMove(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), ctb, callFun)
        end

        print("jfdsljf.....", curPos.x, curPos.y)
        G_dayin(self.bagBtnRect)

        self.touch=nil
        self.dragId=nil
        self.touchedIcon=nil
        self.moveState=-1
    end
end

function hcgcDialog:clkCell(cInfo)
    print("clk.....", cInfo.pid, cInfo.boxInfo and cInfo.boxInfo.curCd, cInfo.boxInfo and cInfo.boxInfo.canGetNum, cInfo.boxInfo and cInfo.boxInfo.curAdd)
    
    local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]     
    -- 可收获
    if cfg.getR then
        local item=FormatItem(cfg.getR)[1]
        local cfgTb=FormatItem(mergeFactoryCfg.limitList)
        for k,v in pairs(cfgTb) do
            if v.key==item.key then
                local useNum=hcgcVoApi:getLimitItemNum(item.key)
                if useNum>=v.num then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_get_max", rd.name),30)
                    do return end
                end
            end
        end

        -- if hcgcVoApi:getEneryNum()<1 and needCostEnery then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_clk_enery"),30)
        --     do return end
        -- end

        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.mergefactory then
                hcgcVoApi:refreshData(sData.data.mergefactory)
                
                -- if needCostEnery then
                --     local curEneryNum=hcgcVoApi:getEneryNum()
                --     hcgcVoApi:setEneryNum(curEneryNum-1) --消耗能量
                -- else
                --     local eNum=FormatItem(cfg.getR)[1].num
                --     hcgcVoApi:setEneryTime(hcgcVoApi:getEneryTime()+eNum)
                -- end

                local rdTb=FormatItem2(cfg.getR, true)
                if rdTb[1] and rdTb[1].key=="sp1" then
                    hcgcVoApi:setEneryNum(hcgcVoApi:getEneryNum()+rdTb[1].num)
                    PlayEffect(audioCfg.hcgc_get_enegry)
                elseif rdTb[1] and (rdTb[1].key=="gems" or rdTb[1].key=="sp2") then
                    PlayEffect(audioCfg.hcgc_get_gold)
                else
                    PlayEffect(audioCfg.hcgc_get_other)
                end

                local function callBack()
                    self:updateTopUI()
                end
                -- 飞的特效
                hcgcVoApi:flyEff(cInfo, callBack)

                -- 收获后消失还是变成另一个
                if cfg.changePid then
                    cInfo.pid=cfg.changePid
                    cInfo.state=1
                    hcgcVoApi:addDragCell(cInfo)
                else
                    hcgcVoApi:clearCell(cInfo)
                end

                self:updateCellInfoPanel(cInfo, true)

                if G_getCache("hcgc_task_guid12")=="true" then
                    hcgcGuide:toNextStep(12, 2, "hcgc_task_guid12")
                end
            end
        end
        local cacheTb,taskInfo=hcgcVoApi:sendCacheData()
        -- if needCostEnery then
        --     cacheTb.eneryNum=cacheTb.eneryNum-1
        -- end
        socketHelper:mergefactory_addrwd(cInfo.pid, cacheTb, taskInfo, onRequestEnd)
    elseif cInfo.boxInfo and cInfo.boxInfo.canGetNum>0 then
        local noCostItem=FormatItem(mergeFactoryCfg.spProp)[1]
        local needCostEnery=noCostItem.key~=cInfo.pid
        self:updateCellInfoPanel(cInfo)
        if hcgcVoApi:getEneryNum()<1 and needCostEnery then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_clk_enery"),30)
            do return end
        end
        -- 点击有次级产物
        local function getFun()
            local poolTb=hcgcVoApi:getPoolByCfg(cfg)
            local cTb=FormatItem(mergeFactoryCfg[poolTb])
            local rix=math.random()
            local rNum=0
            for k,v in pairs(cTb) do
                rNum=rNum+v.num
                if rix<rNum then
                    return v
                end
            end
        end

        local state=mergeFactoryCfg.mergeProp[cInfo.pid].productState or 1
        local isSuccess,targetCell

        if newGuidMgr and newGuidMgr:isNewGuiding() then
            local clkCellTb = newGuidMgr:getGuidCfg().clkCellTb

            -- 新手期连点到目标数量截止，再点就错了
            if clkCellTb==nil then
                do return end
            end
            if clkCellTb[2] and clkCellTb[3] then
                isSuccess,targetCell=hcgcVoApi:addCellByPosId(clkCellTb[2], clkCellTb[3], state)
            end

            if newGuidMgr:checkIs68() then
                local px,py=hcgcVoApi:getCellPos(19)
                newGuidCfg[69].clickRect=CCRectMake(px-36,py-40,150,150)
                newGuidCfg[69].arrowPos=ccp(px+50,G_SH-300)
                newGuidMgr:toNextStep()
            else
                self:guidNext()
            end
        else
            local getItem=hcgcVoApi:getGuidId(cInfo.pid) or getFun()
            isSuccess,targetCell=hcgcVoApi:addCell(getItem.key, state)
        end
        if isSuccess==true then
            PlayEffect(audioCfg.hcgc_pop_props)
            if needCostEnery then
                local curEneryNum=hcgcVoApi:getEneryNum()
                hcgcVoApi:setEneryNum(curEneryNum-1) --消耗能量
            end
            cInfo.boxInfo.canGetNum=cInfo.boxInfo.canGetNum-1 --次级产物数量
            -- 收获几个之后就消失了，没有产出cd
            if cInfo.boxInfo.maxGetNum==nil and cInfo.boxInfo.canGetNum<1 then
                hcgcVoApi:clearCell(cInfo)
            end
            hcgcVoApi:outPutEff(cInfo, targetCell)
            self:updateCellInfoPanel(cInfo, true)

            hcgcVoApi:setGuidId(cInfo.pid)
        end
    else
        self:updateCellInfoPanel(cInfo)
    end
end

-- 播放解锁动画
function hcgcDialog:unlockEffFun(unlockCells)
    for k,v in pairs(unlockCells) do
        hcgcVoApi:delHideCell(v, true)
    end
     hcgcVoApi:refreshCellBkg()

     hcgcVoApi:sendCacheData(true)

    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.drawTaskAward  then
        newGuidMgr:drawTaskAward()
    end
end

function hcgcDialog:initBtnList()
    local state=-1
    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkShowHcgcBtn then
        state=newGuidMgr:checkShowHcgcBtn()
    end
    if state==0 then
        return
    end
    local btnBkg=G_addSp(self.bgLayer, ccp(0,0), "hggc_bottomBkg.png", {anchorCcp=ccp(0,0), childNum=2} )
    self.btnBkg=btnBkg
    local sy=G_getH(btnBkg)*0.5

    local over1=hcgcVoApi:task1_isOver()
    local over2=hcgcVoApi:task2_isOver()
    local isHideTask=over1==true and over2==true
    local len=4
    if isHideTask==true then
        len=len-1
    end

    local sx=G_getCenterSx(G_SW, 120, len, 30)

    local function nextGuid()
        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.closeTask and newGuidMgr:closeTask() then
            self:guidNext()
        end
    end

    if isHideTask==false then
        local function taskFun()
            if newGuidMgr==nil or newGuidMgr:isNewGuiding()==false then
            elseif newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr:checkCanClkTaskBtn() then
            else
                do return end
            end
            local over1=hcgcVoApi:task1_isOver()
            local over2=hcgcVoApi:task2_isOver()
            local isHideTask=over1==true and over2==true
            if isHideTask==true then
                do return end
            end
            hcgcVoApi:showTaskPanel(self.layerNum, nextGuid, self.unlockEffFun)
            if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenHCTaskDialog then
                newGuidMgr:checkIfOpenHCTaskDialog()
            end
        end
        local btn=G_addSp(btnBkg, ccp(sx, 0), "hggc_btn_bkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=2, callFun=taskFun})
        G_addSp(btn, G_getC(btn), "hggc_btn_task.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(btnBkg, ccp(sx,10), getlocal("hcgc_main_btn_lb1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
        sx=sx+150
        self.taskBtn=btn
    end

    if state==1 then
        return
    end

    local function shopFun()
        hcgcVoApi:hideShopIcon()
        hcgcVoApi:showShopPanel(self.layerNum)
    end
    local btn=G_addSp(btnBkg, ccp(sx, 0), "hggc_btn_bkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=200, callFun=shopFun})
    G_addSp(btn, G_getC(btn), "hggc_btn_shop.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(btnBkg, ccp(sx,10), getlocal("hcgc_main_btn_lb2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    self.shopBtn=btn
    sx=sx+150

    local function bagFun()
        if hcgcVoApi:getFullStep()==2 then
            hcgcGuide:toNextStep(7, 3, "hcgc_task_guid7")
        end
        hcgcVoApi:showBagPanel(self.layerNum)
    end
    local storeBtn=G_addSp(btnBkg, ccp(sx, 0), "hggc_btn_bkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=2, callFun=bagFun})
    G_addSp(storeBtn, G_getC(storeBtn), "hggc_btn_bag.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(btnBkg, ccp(sx,10), getlocal("hcgc_main_btn_lb3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    local btnW=G_getW(storeBtn)
    local btnH=G_getH(storeBtn)
    self.bagBtnRect={x=sx-btnW*0.5, y=0, w=btnW, h=btnH}
    sx=sx+150

    self:addBag2Icon()
end

function hcgcDialog:addBag2Icon()
    -- 新手的时候，前期不显示按钮会未初始化
    if self.btnBkg==nil then
        return
    end
    local btnBkg=self.btnBkg
    local bagTb2=hcgcVoApi:getBag2()
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=hcgcVoApi:getDragCellData()
    local over1=hcgcVoApi:task1_isOver()
    local over2=hcgcVoApi:task2_isOver()
    local isHideTask=over1==true and over2==true
    local len=4
    if isHideTask==true then
        len=len-1
    end

    local sx=G_getCenterSx(G_SW, 120, len, 30)+(isHideTask==false and 450 or 300)

    local function getFun()
        if bagTb2[1]==nil then
            do return end
        end
        local addSuccess,cInfo=hcgcVoApi:addCell(bagTb2[1])

        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.mergefactory then
                hcgcVoApi:refreshData(sData.data.mergefactory)

                hcgcVoApi:outPutEff_bag(cInfo, self.bagBtnRect)
                
                table.remove(bagTb2, 1)

                if bagTb2[1] then
                    self.bagSp:initWithSpriteFrameName("hcgc_icon_"..bagTb2[1]..".png")
                    self.bagSpBkg:initWithSpriteFrameName("hcgc_btnBkg2.png")
                else
                    self.bagSpBkg:initWithSpriteFrameName("hcgc_btnBkg3.png")
                    self.bagSp:removeFromParentAndCleanup(true)
                    self.bagSp=nil
                    if self.bagEff then
                        self.bagEff:stopAllActions()
                        self.bagEff:removeFromParentAndCleanup(true)
                        self.bagEff=nil
                    end
                end

                if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr:checkIs67() then
                    local px,py=hcgcVoApi:getCellPos(17)
                    newGuidCfg[68].clickRect=CCRectMake(px-36,py-40,150,150)
                    newGuidCfg[68].arrowPos=ccp(px+50,G_SH-300)
                    newGuidMgr:toNextStep()
                end
            end
        end
        if addSuccess==true then
            cInfo.dragSp:setPosition(bkgX+self.bagBtnRect.x+150, self.bagBtnRect.y+self.bagBtnRect.h*0.5-(bkgY-bkgH))
            local tb, taskInfo=hcgcVoApi:sendCacheData()
            socketHelper:mergefactory_usep(bagTb2[1], tb, taskInfo, onRequestEnd)
        end
    end
    if self.bagSpBkg==nil then
        self.bagSpBkg=G_addSp(self.btnBkg, ccp(sx, 55), "hcgc_btnBkg3.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=getFun})
    end
    if bagTb2[1] then
        self.bagSpBkg:initWithSpriteFrameName("hcgc_btnBkg2.png")
    else
        self.bagSpBkg:initWithSpriteFrameName("hcgc_btnBkg3.png")
        if self.bagEff then
            self.bagEff:stopAllActions()
            self.bagEff:removeFromParentAndCleanup(true)
            self.bagEff=nil
        end
    end
    
    if bagTb2[1] and self.bagSp==nil then
        self.bagSp=G_addSp(self.btnBkg, ccp(sx, 55), "hcgc_icon_"..bagTb2[1]..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=getFun})

        local scaleTo1=CCScaleTo:create(0.18, 1.3)
        local scaleTo2=CCScaleTo:create(0.18, 0.9)
        local scaleTo3=CCScaleTo:create(0.18, 1.2)
        local scaleTo4=CCScaleTo:create(0.18, 1)
        local acDelay = CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        acArr:addObject(scaleTo3)
        acArr:addObject(scaleTo4)
        acArr:addObject(acDelay)
        local seq=CCSequence:create(acArr)
        self.bagSp:runAction(CCRepeatForever:create(seq))

        self.bagEff=G_addOneEff(self.bagSpBkg, ccp(G_getW(self.bagSpBkg)*0.5, G_getH(self.bagSpBkg)*0.5+30), 14, "hcgc_bagEff", {delay=0.05, anchorCcp=ccp(0.5,0.5), isblend=false})
    elseif bagTb2[1] and self.bagSp~=nil then
        self.bagSp:initWithSpriteFrameName("hcgc_icon_"..bagTb2[1]..".png")
    end
end

function hcgcDialog:startGuid1()
    local cfg=newGuidCfg[newGuidMgr:getCurStep()]
    if cfg.move==true then

        if self.guidArrowSp then
            self.guidArrowSp:stopAllActions()
            self.guidArrowSp:removeFromParentAndCleanup(true)
            self.guidArrowSp=nil
        end
        if self.guidMaskSp then
            self.guidMaskSp:removeFromParentAndCleanup(true)
            self.guidMaskSp=nil
        end

        self.guidMaskSp=G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 60), {anchorCcp=ccp(0,1), childNum=100, layerNum=self.layerNum+1, touchNum=10, opacity=200} )
        self.clkCidTb=cfg.cellTb
        local allCellTb=hcgcVoApi:getCellList()
        local cInfo1=allCellTb[cfg.cellTb[1]]
        local pos1=ccp(cInfo1.sx+cInfo1.cw, cInfo1.sy)
        local cInfo2=allCellTb[cfg.cellTb[2]]
        local pos2=ccp(cInfo2.sx+cInfo2.cw, cInfo2.sy)

        self.guidArrowSp=G_addSp(self.bgLayer, pos1, "hggc_handle.png", {anchorCcp=ccp(0.5,0.5), childNum=hcgcVoApi:getAllChildNum()+1000, opacity=200} )
        self.guidArrowSp:setScale(1.2)

        local function callBack()
            self.guidArrowSp:setVisible(false)
        end
        local function callBack2()
            self.guidArrowSp:setPosition(pos1)
            self.guidArrowSp:setScale(1.2)
            self.guidArrowSp:setVisible(true)
        end
        local scaleTo = CCScaleTo:create(0.5, 1)
        local moveTo = CCMoveTo:create(1,pos2)
        local callFunc=CCCallFunc:create(callBack)
        local callFun2=CCCallFunc:create(callBack2)
        local acDelay = CCDelayTime:create(0.3)
        local acArr = CCArray:create()
        acArr:addObject(scaleTo)
        acArr:addObject(moveTo)
        acArr:addObject(callFunc)
        acArr:addObject(acDelay)
        acArr:addObject(callFun2)
        local seq = CCSequence:create(acArr)
        self.guidArrowSp:runAction(CCRepeatForever:create(seq))
    elseif cfg.clkCellTb~=nil then
        if self.guidArrowSp_clk then
            self.guidArrowSp_clk:stopAllActions()
            self.guidArrowSp_clk:removeFromParentAndCleanup(true)
            self.guidArrowSp_clk=nil
        end

        local guidCfg=newGuidMgr:getGuidCfg()
        local clkId=guidCfg.clkCellTb[1]
        local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=hcgcVoApi:getDragCellData()
        local j,i=hcgcVoApi:getHLById(clkId)
        local cx=(j-1)*cw
        local cy=(i-1)*cw
        local sx=cx+bkgX
        local sy=bkgY-bkgH+cy

        self.guidArrowSp_clk=G_addSp(self.bgLayer, ccp(sx+cw,sy), "hggc_handle.png", {anchorCcp=ccp(0.5,0.5), opacity=200, childNum=hcgcVoApi:getAllChildNum()+1000} )
        
        local scaleTo1 = CCScaleTo:create(0.1, 0.8)
        local scaleTo2 = CCScaleTo:create(0.1, 1)
        local acDelay = CCDelayTime:create(0.5)

        local acArr = CCArray:create()
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        acArr:addObject(acDelay)
        local seq = CCSequence:create(acArr)
        self.guidArrowSp_clk:runAction(CCRepeatForever:create(seq))

    end
end

function hcgcDialog:guidNext()
    if newGuidMgr and newGuidMgr:isNewGuiding() then
    else
        do return end
    end
    newGuidMgr:toNextStep()
    self.clkCidTb=nil
    if self.guidArrowSp then
        self.guidArrowSp:stopAllActions()
        self.guidArrowSp:removeFromParentAndCleanup(true)
        self.guidArrowSp=nil
    end
    if self.guidMaskSp then
        self.guidMaskSp:removeFromParentAndCleanup(true)
        self.guidMaskSp=nil
    end
    if self.guidArrowSp_clk then
        self.guidArrowSp_clk:stopAllActions()
        self.guidArrowSp_clk:removeFromParentAndCleanup(true)
        self.guidArrowSp_clk=nil
    end
    if newGuidMgr and newGuidMgr:isNewGuiding() and (newGuidMgr:isInHCStep()==true or newGuidMgr:isInCLKStep()==true) then
        local function callFun()
            self:startGuid1()
        end
        E_dealyFun(self.bgLayer, 0.5, callFun)
    end
end

function hcgcDialog:checkGuid()
    local state1,state2=hcgcVoApi:taskHasDraw()
    local curIdx=hcgcVoApi:getCurTask1Idx()
    if G_getCache("hcgc_task_guid2")=="true" then
        hcgcGuide:toNextStep(2, 1, "hcgc_task_guid2")
    -- elseif curIdx==6 and state1==true and G_getCache("hcgc_task_guid4")~="false" then
    --     self.guidTick=false
    --     G_setCache("hcgc_task_guid4", "true")
    --     hcgcGuide:toNextStep(4, 1, "hcgc_task_guid4")
    else
        self:checkGuid2()
    end
    
    hcgcVoApi:checkTaskGuid_n1()
end

function hcgcDialog:checkGuid2()
    -- G_setCache("hcgc_task_guid7", "false")
    if (hcgcVoApi:getFullStep()==nil and hcgcVoApi:IsFull()==false) or G_getCache("hcgc_task_guid7")=="false" then
        do return end
    end
    G_setCache("hcgc_task_guid7", "true")
    hcgcVoApi:setFullStep(1)
    hcgcGuide:toNextStep(7, 1, "hcgc_task_guid7")

end


