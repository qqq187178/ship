

-- 合成工厂
acZqjlDialog=commonDialog:new(closeCallFunc)

function acZqjlDialog:new(closeCallFunc)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.closeCallFunc=closeCallFunc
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
    nc.guidTick=0
    nc.isFirst8=true

    G_ap("public/acZqjl")
    G_ap("public/hcgc/hggc_icon")
    G_ap("public/towerDefence/tdSelectChapter", 1, true)
    G_ap("public/dormitory/dormitoryImage")
    

    return nc
end

function acZqjlDialog:dispose()
    if self.closeCallFunc then
        self.closeCallFunc()
    end
    acZqjlVoApi:sendCacheData(true)
    self.btnBkg=nil
    self.bagSpBkg=nil
    if self.lingtEff then
        self.lingtEff:stopAllActions()
        self.lingtEff:removeFromParentAndCleanup(true)
        self.lingtEff=nil
    end
    self.canTick=false
    acZqjlVoApi:clearCellSp()
    -- eventDispatcher:removeEventListener("event.hcgc.updateCell",self.ucFun)
    G_rp("public/acZqjl")
    G_rp("public/hcgc/hggc_icon")
    G_rp("public/towerDefence/tdSelectChapter", 1)
    G_rj("public/joinAllianceFirst/joinalliance_first_Mbg.jpg")
    G_rp("public/dormitory/dormitoryImage")
    

    PlayBackGroundEffect(audioCfg.backGround)

end

function acZqjlDialog:initTableView()
    SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
    local jpgBkg=G_addSp_noPlist(self.bgLayer, "public/acZqjl_bkg.jpg", ccp(0,G_SH), {anchorCcp=ccp(0,1), childNum=1})
    jpgBkg:setScaleY(G_SH/G_getH(jpgBkg))
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.closeBtnItem:setVisible(false)
    self.titleLabel:setPosition(9999,9)
    self.bgLayer:setOpacity(0)
    local function closeHandler()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-5, G_SH-10), "", "acZqjl_close.png", "acZqjl_close.png", closeHandler, {anchorCcp=ccp(1,1), childNum=10})

    -- 活动时间
    G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-G_is5x(80,50)),(getlocal("activity_timeLabel") .. " " .. acZqjlVoApi:getTimeStr()), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=5, fColor=ccc3(0, 0, 0)})

    self.allChildNum=acZqjlVoApi:getAllChildNum() --格子的层级上限

    self:initTop()
    self:updateCellInfoPanel()
    self:initDragCell()
    self:initBtnList()


    local function xxxFun(cInfo, isRefresh)
        self:updateCellInfoPanel(cInfo, isRefresh)
    end
    acZqjlVoApi:setUpdateCurSpFun(xxxFun)

    self.canTick=true

    acZqjlVoApi:checkDelCell()

    require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlGuide"
    if acZqjlGuide:getNewGuideStep()>2 then
        acZqjlGuide:setLocalStep_end()
    else
        if acZqjlGuide:isEnd()==false then
            if acZqjlGuide:getCurStep()==nil or acZqjlGuide:getCurStep()<2 then
                acZqjlGuide:showGuid()
            else
                self:guidNext(acZqjlGuide:getCurStep()-1)
            end
        end
    end

    -- acZqjlVoApi:sendCacheData(true)
end

function acZqjlDialog:initTop()
    local titleBkg=G_addScale9Sp(self.bgLayer, ccp(0,G_SH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,1), opacity=0} )
    local sy=G_getH(titleBkg)*0.5

    local function updateUI()
        self:updateTopUI()
    end

    local function buyGem()
        local function gotoChargeFun()
            G_goToDialog("gb",self.layerNum,true)
        end
        smallDialog:initSureAndCancle("acZqjlBkg.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("hcgc_main_title_tips_gotoCharge") , nil, self.layerNum + 1)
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
        acZqjlVoApi:showBuySp2Panel(self.layerNum, updateUI)
    end
    local resSp=G_addSp(titleBkg, ccp(sx,sy), "zqjl_icon_sp2.png", {anchorCcp=ccp(0,0.5), scale=0.5, childNum=3})
    sx=sx+G_getW(resSp)*0.5
    self.resLb=G_addLb(titleBkg, ccp(sx,sy), FormatNumber(acZqjlVoApi:getSp2Num()), 18, {anchorCcp=ccp(0,0.5), childNum=3})
    G_addSp(titleBkg, ccp(sx+G_getW(self.resLb)*0.5,sy), "hcgc_numBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    sx=sx+66
    local plusSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_plus.png", {anchorCcp=ccp(0,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=buyRes})
    sx=sx+G_getW(plusSp)+10

    local function buyEnergy()
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        if acZqjlVoApi:getBuyEneryNum()>=acCfg.buyEnergyLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_title_tips_buyEnery2"),30)
        else
            acZqjlVoApi:showBuyEneryPanel(self.layerNum, updateUI)
        end
    end
    local enerySp=G_addSp(titleBkg, ccp(sx,sy), "zqjl_icon_sp1.png", {anchorCcp=ccp(0,0.5), scale=0.5, childNum=3})
    sx=sx+G_getW(enerySp)*0.5-6
    self.eneryLb=G_addLb(titleBkg, ccp(sx,sy), acZqjlVoApi:getEneryNum(), 20, {anchorCcp=ccp(0,0.5), childNum=3})
    G_addSp(titleBkg, ccp(sx+G_getW(self.eneryLb)*0.5,sy), "hcgc_numBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    sx=sx+96
    local plusSp=G_addSp(titleBkg, ccp(sx,sy), "hcgc_plus.png", {anchorCcp=ccp(0,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=buyEnergy})
    

    local function infofun()
       acZqjlVoApi:showInfoPanel(self.layerNum)
    end
    G_addBtn(titleBkg, self.layerNum, ccp(G_SW-140, sy), "", "hcgc_infoBtn.png","hcgc_infoBtn.png", infofun, {anchorCcp=ccp(0.5,0.5)})
end

function acZqjlDialog:updateTaskIcon( ... )
    local vo=acZqjlVoApi:getAcVo()
    local cfg=vo.acCfg.dailyTaskList
    local canOk=false
    for k,v in pairs(cfg) do
        local taskName,taskState=acZqjlVoApi:tab1TaskInfo(k, v.value)
       
        if taskState==2 then
            canOk=true
        end
    end
    if canOk==false then
        local allTaskList = acZqjlVoApi:getNtask()
        local cfg=vo.acCfg.taskList
        for k,v in pairs(allTaskList) do
            local tcfg=cfg[k]
            if tcfg.needP==nil then
                break
            end
            local ok2=true
            local needTb=FormatItem(tcfg.needP, true, true)
            for j = 1, #needTb do
                local hasNum=acZqjlVoApi:findCellNum(needTb[j].key)
                print("sldfjsljfd", hasNum, needTb[j].key)
                local needNum=needTb[j].num
                if hasNum<needNum then
                    ok2=false
                end
            end
            if ok2==true then
                canOk=true
                break
            end
        end
    end
    if canOk and self.taskBtn and self.taskTipsSp==nil then
        self.taskTipsSp=G_addSp(self.taskBtn, ccp(G_getW(self.taskBtn)-8, G_getH(self.taskBtn)-15), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif canOk==false and self.taskTipsSp then
        self.taskTipsSp:removeFromParentAndCleanup(true)
        self.taskTipsSp=nil
    end
end

function acZqjlDialog:updateShopIcon( ... )
    local isShow=acZqjlVoApi:getShopIcon()
    if isShow and self.shopBtn and self.shopTipsSp==nil then
        self.shopTipsSp=G_addSp(self.shopBtn, ccp(G_getW(self.shopBtn)-8, G_getH(self.shopBtn)-15), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif isShow==false and self.shopTipsSp then
        self.shopTipsSp:removeFromParentAndCleanup(true)
        self.shopTipsSp=nil
    end
end

function acZqjlDialog:tick()
    if self.canTick==false then
        do return end
    end
    if self.guidTick>0 then
        self.guidTick=self.guidTick-1
        if self.guidTick<1 then
            self.guidTick=0
            self:guidNext()
        end
    end

    if acZqjlGuide and acZqjlGuide:isEnd() then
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
    end
    self:updateTopUI()
    self:updateTaskIcon()
    self:updateShopIcon()

    acZqjlVoApi:checkTaskOk()

    local bagTb2=acZqjlVoApi:getBag2()
    if bagTb2[1]==nil and self.bagSp~=nil then
        self:addBag2Icon()
    elseif bagTb2[1]~=nil and self.bagSp==nil then
        self:addBag2Icon()
    end
    
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local curEneryNum=acZqjlVoApi:getEneryNum()
    local maxEneryNum=acCfg.energyStore
    local eneryCdNum=acCfg.energyCd

    -- 如果时间大于恢复时间
    local lTime=base.serverTime-acZqjlVoApi:getEneryTime()
    if lTime>=eneryCdNum then
        local addNum=math.floor(lTime/eneryCdNum)
        if curEneryNum+addNum>=acCfg.energyStore then
            -- acZqjlVoApi:setEneryNum(zqjlCfg.energyStore) --添加体力
        else
            acZqjlVoApi:setEneryNum(curEneryNum+addNum) --添加体力
        end
        lTime=lTime%eneryCdNum
        acZqjlVoApi:setEneryTime(base.serverTime-lTime) --计算新的起始时间
    end

    local curEneryNum=acZqjlVoApi:getEneryNum()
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
        acZqjlVoApi:sendCacheData(true)
        self.reqIdx=1
    else
        self.reqIdx=self.reqIdx+1
    end

    local cellTb=acZqjlVoApi:getCellList()
    for k,v in pairs(cellTb) do
        -- 所有宝箱类如果未到积累上限，走计时恢复

        local acCfg=acZqjlVoApi:getAcVo().acCfg
        local cfg=acCfg.mergeProp[v.pid]
       
        if v.boxInfo and v.boxInfo.maxGetNum and v.boxInfo.canGetNum<v.boxInfo.maxGetNum and not(v.boxInfo.getNum>#cfg.productCd and cfg.putProp) then
            if cfg.putProp and v.boxInfo.canGetNum>0 and v.boxInfo.curCd==nil then
            else
                if v.boxInfo.curCd==nil then
                    v.boxInfo.curCd=cfg.productCd[v.boxInfo.getNum] --产出次级产物cd
                    v.boxInfo.curAdd=cfg.productAdd[v.boxInfo.getNum]
                end
                v.boxInfo.curCd=v.boxInfo.curCd-1
                -- if v.pid=="p305" then
                --     print("box....pid,cd", v.pid, v.boxInfo.curCd)
                -- end
                if v.boxInfo.curCd<1 then
                    v.boxInfo.canGetNum=math.min(v.boxInfo.canGetNum+v.boxInfo.curAdd, v.boxInfo.maxGetNum)
                    v.boxInfo.getNum=v.boxInfo.getNum+1 --当前第几次收获

                    if cfg.putProp then
                        v.boxInfo.curCd=nil
                        v.boxInfo.getNum=100
                        v.boxInfo.curAdd=0
                    else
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
                        acZqjlVoApi:checkEff(cInfo)
                    end
                end
            end
        elseif v.boxInfo and v.boxInfo.clockSp then
            v.boxInfo.curCd=nil
            v.boxInfo.curAdd=0
            v.boxInfo.clockSp:removeFromParentAndCleanup(true)
            v.boxInfo.clockSp=nil
        end

        acZqjlVoApi:checkEff(v)
    end

    self.tickCount=self.tickCount+1

    if self.tickCount>3 then
        self.tickCount=0
        acZqjlVoApi:findCanHcEff()
    end

    if acZqjlGuide:isStep2()==true and self.guidArrowSp_clk==nil then
        self:startGuid1()
    elseif acZqjlGuide:isStep8()==true and self.isFirst8==true then
        self.isFirst8=false
        self:startGuid1()
    end
end

-- 当前点击框
function acZqjlDialog:updateCurSp(cInfo)
    if cInfo and cInfo.pid then
        local cw=acZqjlVoApi:getDragCellW()
        if self.curSp==nil then
            self.curSp=G_addSp(self.dragBkg, ccp(cInfo.cx, cInfo.cy), "hcgc_cur.png", {anchorCcp=ccp(0.5,0.5), childNum=acZqjlVoApi:getAllChildNum()+1})
            G_addSp(self.curSp, ccp(0,0), "hcgc_cur2.png", {anchorCcp=ccp(0,0), tag=999})
        else
            self.curSp:setPosition(cInfo.cx, cInfo.cy)
        end
        self.curSp:stopAllActions()
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        if acCfg.mergeProp[cInfo.pid].upPid==nil then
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
            acZqjlVoApi:eff_select_huXi(cInfo, self.curSp)
        end
    else
        if self.curSp then
            self.curSp:setPosition(9999,999)
        end
    end
end

function acZqjlDialog:updateCellInfoPanel(cInfo, isRefresh)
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
    self.titleBkg=G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5,G_SH-G_is5x(110,80)), "acZqjl_lbBkg.png", CCRect(2, 2, 2, 2), CCSizeMake(592,108), {anchorCcp=ccp(0.5,1), childNum=2} )

    if cInfo==nil or cInfo.pid==nil then
        G_addWrapLb(self.titleBkg, ccp(10, G_getH(self.titleBkg)*0.5), getlocal("hcgc_main_top_desc"), 22, G_getW(self.titleBkg)-20, {anchorCcp=ccp(0,0.5), fColor=G_tabTitleColorSelected})
        do return end
    end
    self.showCellInfoCId=cInfo.cId
    local bw=G_getW(self.titleBkg)
    local bh=G_getH(self.titleBkg)
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.mergeProp[cInfo.pid]
    local lvStr=getlocal("zqjl_cell_info_title"..cfg.pType)..G_LV()..cfg.lv
    local nameLb=G_addLb(self.titleBkg, ccp(10,G_getH(self.titleBkg)-15), lvStr, 20, {anchorCcp=ccp(0,1)})

    local lbW=400
    if cInfo.boxInfo and cInfo.boxInfo.canGetNum<1 and cInfo.boxInfo.curCd then
        lbW=300
    end
    G_addWrapLb(self.titleBkg, ccp(10, G_getH(self.titleBkg)*0.36), getlocal("zqjl_item_desc_"..cInfo.pid), G_getLS(20,16), lbW,{anchorCcp=ccp(0,0.5), fColor=G_tabTitleColorSelected})

    local function unLockCallFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.zqjl~=nil then
                    acZqjlVoApi:refreshData(sData.data.zqjl)

                    -- if cfg.cleanCost then
                    --     local diffGems = playerVoApi:getGems()-cfg.cleanCost
                    --     playerVoApi:setValue("gems",diffGems)
                    -- end
                    acZqjlVoApi:unLockCell(cInfo)
                    self:updateCellInfoPanel(cInfo, true)
                end
            end
        end
        socketHelper:zqjl_unLock(cfg.cleanCost, cInfo.pid, onRequestEnd)
    end
    local function infofun()
        if acZqjlGuide:isStep3()==true then
            acZqjlGuide:toNextStep()
        end
        local function callDisFun()
            if acZqjlGuide:isStep4()==true then
                self:guidNext()
            end
        end
        acZqjlVoApi:showCellInfoPanel(self.layerNum, cInfo.pid, callDisFun)

    end
    G_addBtn(self.titleBkg, self.layerNum, ccp(bw-25, bh-25), "", "new_info_btn.png","new_info_btn_down.png", infofun, {anchorCcp=ccp(0.5,0.5)})

    local function sellFun()
        local function sureFun()
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data.zqjl~=nil then
                        acZqjlVoApi:refreshData(sData.data.zqjl)

                        PlayEffect(audioCfg.hcgc_sell)
                        acZqjlVoApi:clearCell(cInfo)
                        self:updateCellInfoPanel(cInfo, true)

                        local award={}
                        award.merge={}
                        award.merge[1]={}
                        award.merge[1]["sp2"]=cfg.sellGet
                        FormatItem2(award, nil, true)
                    end
                end
            end
            socketHelper:zqjl_sell(cInfo.pid, onRequestEnd)
        end
        local tipStr=getlocal("acZqjl_cell_info_tips_remove", {cfg.sellGet})
        smallDialog:initSureAndCancle("acZqjlBkg.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFun, getlocal("dialog_title_prompt"), tipStr , nil, self.layerNum + 1)
    end
    local function unLockFun()
        local costNum=cfg.cleanCost
        local tipStr=getlocal("hcgc_cell_info_tips_unlock", {costNum})
        G_checkGem(costNum,tipStr,self.layerNum,unLockCallFun,nil,"acZqjlBkg.png")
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
                        if sData.data.zqjl~=nil then
                            acZqjlVoApi:refreshData(sData.data.zqjl)

                            -- local diffGems = playerVoApi:getGems()-costNum
                            -- playerVoApi:setValue("gems",diffGems)

                            -- print("dsljfdlsjdflsf", costNum, diffGems)
                            local acCfg=acZqjlVoApi:getAcVo().acCfg
                            local cfg=acCfg.mergeProp[cInfo.pid]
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
                socketHelper:zqjl_speed(costNum, cInfo.pid, onRequestEnd)
            end

            local tipStr=getlocal("hcgc_qs_speed_cd", {costNum})
            G_checkGem(costNum,tipStr,self.layerNum,sureSpeedFun,nil,"acZqjlBkg.png")
        end
    end

    local btnX=G_SW-120
    local btnY=5
    local lbY=42

    if cfg.sellGet and cInfo.state==1 then
        -- 卖出可得到货币
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "zqjl_icon_sp2.png", {anchorCcp=ccp(1,0), scale=0.5})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), cfg.sellGet, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_sell"), "newUI_btn4.png","newUI_btn4.png", sellFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        btnX=btnX-150
    end
    if cfg.cleanCost and cInfo.state==2 then
        -- 若为锁定状态，清除锁定状态需要消耗的钻石
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), cfg.cleanCost, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_unlock"), "newUI_btn5.png","newUI_btn5.png", unLockFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        btnX=btnX-150
    end
    if cInfo.boxInfo and cInfo.boxInfo.canGetNum<1 and cInfo.boxInfo.curCd then
        -- 加速消耗钻石
        local needTime=cInfo.boxInfo.curCd
        local costNum=math.ceil(needTime/cfg.speedUpCost[1])*cfg.speedUpCost[2]
        local gemsp=G_addSp(self.titleBkg, ccp(btnX-5,lbY), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(self.titleBkg, ccp(btnX-5,lbY+5), costNum, 20, {anchorCcp=ccp(0,0)})
        G_addBtn(self.titleBkg, self.layerNum, ccp(btnX, btnY), getlocal("hcgc_cell_info_speed"), "newUI_btn5.png","newUI_btn5.png", speedFun, {anchorCcp=ccp(0.5,0), scale=0.8})
    end
    if cfg.putProp and cInfo.boxInfo==nil then
        -- 需要投放物品的
        local obj={}
        obj.zqjl={}
        obj.zqjl[1]={}
        obj.zqjl[1][cfg.putProp]=1
        local item=FormatItem(obj)[1]

        local function showInfoFun()
            acZqjlVoApi:showCellInfoPanel(self.layerNum, item.key)
        end
        local icon=G_addItem(self.titleBkg, self.layerNum, ccp(btnX-20, btnY+10), 80, item, {anchorCcp=ccp(0.5,0), touchNum=3, callFun=showInfoFun, isShowNum=false, isHideInfoPanelNum=true})
        G_addLb(self.titleBkg, ccp(btnX-20,5), "0/1", 20, {anchorCcp=ccp(0.5,0)})

    end

--     sellGet=卖出可得到货币；
-- cleanCost=若为锁定状态，清除锁定状态需要消耗的钻石；
-- speedUpCost=加速消耗钻石，形如{x,y}：x表示加速单位时间（以秒计算），y表示每单位时间消耗钻石数。如{60,1}表示每60秒加速时间=1钻石，每60秒刷新一次消耗钻石数量；sellGet=卖出可得到货币；

end

function acZqjlDialog:updateTopUI()
    self.gemLb:setString(FormatNumber(playerVoApi:getGems()))
    self.resLb:setString(FormatNumber(acZqjlVoApi:getSp2Num()))
    self.eneryLb:setString(acZqjlVoApi:getEneryNum())
    if self.eneryTimeLb then
        local posTb=ccp(G_getPx(self.eneryLb)+G_getW(self.eneryLb)+10, G_getPy(self.eneryLb))
        self.eneryTimeLb:setPosition(posTb)
    end
end

function acZqjlDialog:initDragCell()
    local bkgX,bkgY,bkgW,bkgH,cellW=acZqjlVoApi:getDragCellData(sid)
    local cellH=cellW

    -- skill
    local bkg=G_addScale9Sp(self.bgLayer, ccp(bkgX-6, bkgY+6), "acZqjl_cellBigBkg.png", CCRect(42, 42, 2, 2), CCSizeMake(bkgW+12, bkgH+12), {anchorCcp=ccp(0,1)} )

    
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

    self.dragBkg=G_addScale9Sp(dragLayer, ccp(0,0), "acZqjl_cell1.png", CCRect(1, 1, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,1), opacity=0} )
    for i=1,bkgH/cellH do
        for j=1,bkgW/cellW do
            local cellId=(i-1)*(bkgW/cellW)+j
            local pos=ccp(j*cellW-cellW, i*cellH-cellH)
            local cellSp=G_addSp(self.dragBkg, pos, "acZqjl_cell"..(cellId%2==0 and 1 or 2)..".png", {anchorCcp=ccp(0,0), tag=100000+cellId})
            -- G_addLb(cellSp, G_getC(cellSp), cellId, 50, {anchorCcp=ccp(0.5,0.5), childNum=10000})
        end
    end
    local maskSp=G_addSp(self.dragBkg, ccp(0,0), "acZqjl_mask.png", {anchorCcp=ccp(0,0), childNum=6} )
    acZqjlVoApi:setCellShowBkg(bkg,maskSp)

    maskSp:setScaleX(bkgW/G_getW(maskSp))
    maskSp:setScaleY(bkgH/G_getH(maskSp))

    acZqjlVoApi:initDragCell(self.dragBkg)
    -- acZqjlVoApi:refreshCellBkg()
end

function acZqjlDialog:getDragSp(x, y)
    local dragId,dragInfo=acZqjlVoApi:getDragInfo(x,y)

    local dragSp
    if dragInfo then
        dragSp=tolua.cast(self.dragBkg:getChildByTag(dragId),"CCSprite")
    end
    return dragId,dragSp
end

function acZqjlDialog:touchEvent(fn,x,y,touch)
    
    if self.canTouch==false then
        do return end
    end
    if self.guidTick>0 then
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

        if acZqjlVoApi:cellIsHide(dragId)==true then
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
        self.lastTouchDownPoint=self.firstOldPos
        
        return 1
    elseif fn=="moved" then
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        -- moveDisPos.x=math.floor(moveDisPos.x/cellW+0.5)*cellW
        -- moveDisPos.y=math.floor(moveDisPos.y/cellW+0.5)*cellW

        local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
        -- 部分安卓设备可能存在灵敏度问题
        if G_isIOS()==false then
            if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                do return end
            end
        else
            if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<50 then
                do return end
            end
        end

        print("fjdsljfldsjfldsfj", (math.abs(moveDisPos.y)+math.abs(moveDisPos.x)))

        local info=acZqjlVoApi:getCellList()[self.dragId]
        if self.touchedIcon==nil or tolua.cast(self.touchedIcon, "CCSprite")==nil or info.state==nil or info.state~=1 or acZqjlGuide:isInCLKStep()==true then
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
               local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=acZqjlVoApi:getDragCellData()
               self.lingtEff:setPosition(ccp(bkgX+self.bagBtnRect.x, self.bagBtnRect.y+self.bagBtnRect.h*0.5-(bkgY-bkgH)))
            end
        elseif acZqjlVoApi:canHC2(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), self.clkCidTb) then
            -- hc
            local cid, hNum, lNum=acZqjlVoApi:getCidByPos(ccp(curPos.x,curPos.y))
            local oldCell=acZqjlVoApi:getCellList()[cid]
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
                local idx,cInfo=acZqjlVoApi:getDragInfo(curPos.x, curPos.y)
                if idx and cInfo and cInfo.pid and cInfo.state~=3 then
                    if acZqjlGuide:isStep5()==true then
                        self:guidNext()
                    end
                    if cInfo.state==1 then
                        if acZqjlGuide:isStep2()==true then
                            self:guidNext()
                            self:updateCellInfoPanel(cInfo)
                        elseif acZqjlGuide:isStep9()==true or acZqjlGuide:isStep10()==true or acZqjlGuide:isStep11()==true then
                            self:clkCell(cInfo)
                            self:guidNext()
                        elseif self.showCellInfoCId~=nil and self.showCellInfoCId==cInfo.cId then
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
                if acZqjlVoApi:getFullStep()==1 then
                end
               print("bag....")
                acZqjlVoApi:pushBag(self.dragId) 
            end
        else
            local function callFun( ... )
                if acZqjlGuide:isStep6()==true then
                    self:guidNext()
                elseif acZqjlGuide:isStep8()==true then
                    self.guidTick=3+1
                    if self.guidArrowSp then
                        self.guidArrowSp:stopAllActions()
                        self.guidArrowSp:removeFromParentAndCleanup(true)
                        self.guidArrowSp=nil
                    end
                end
            end
            self:updateCellInfoPanel(cInfo, true)
            -- acZqjlVoApi:checkMove(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), self.clkCidTb, callFun)
            local ctb=self.clkCidTb
            -- if acZqjlVoApi:getFullStep()==1 then
            --     ctb={0,25}
            -- end

            acZqjlVoApi:checkMove(self.touchRect, self.dragId, ccp(curPos.x,curPos.y), ctb, callFun)
        end

        -- print("jfdsljf.....", curPos.x, curPos.y)
        -- G_dayin(self.bagBtnRect)

        self.touch=nil
        self.dragId=nil
        self.touchedIcon=nil
        self.moveState=-1
    end
end

function acZqjlDialog:clkCell(cInfo)
    print("clk.....", cInfo.pid, cInfo.boxInfo and cInfo.boxInfo.curCd, cInfo.boxInfo and cInfo.boxInfo.canGetNum, cInfo.boxInfo and cInfo.boxInfo.curAdd)
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.mergeProp[cInfo.pid]
    -- 可收获
    if cfg.getR then
        local item=FormatItem(cfg.getR)[1]
        local cfgTb=FormatItem(acCfg.limitList)
        for k,v in pairs(cfgTb) do
            if v.key==item.key then
                local useNum=acZqjlVoApi:getLimitItemNum(item.key)
                if useNum>=v.num then
                    local nameStr = item.name=="zqjl_item_name_sp1" and getlocal("alienMonster_power") or item.name
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_get_max", {nameStr}),30)
                    do return end
                end
            end
        end

        -- if acZqjlVoApi:getEneryNum()<1 and needCostEnery then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_clk_enery"),30)
        --     do return end
        -- end

        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zqjl then
                acZqjlVoApi:refreshData(sData.data.zqjl)
                
                -- if needCostEnery then
                --     local curEneryNum=acZqjlVoApi:getEneryNum()
                --     acZqjlVoApi:setEneryNum(curEneryNum-1) --消耗能量
                -- else
                --     local eNum=FormatItem(cfg.getR)[1].num
                --     acZqjlVoApi:setEneryTime(acZqjlVoApi:getEneryTime()+eNum)
                -- end

                local rdTb=FormatItem2(cfg.getR, true)
                if rdTb[1] and rdTb[1].key=="sp1" then
                    acZqjlVoApi:setEneryNum(acZqjlVoApi:getEneryNum()+rdTb[1].num)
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
                acZqjlVoApi:flyEff(cInfo, callBack)

                -- 收获后消失还是变成另一个
                if cfg.changePid then
                    acZqjlVoApi:clearCell(cInfo)
                    cInfo.pid=cfg.changePid
                    cInfo.state=1
                    acZqjlVoApi:addDragCell(cInfo)
                else
                    acZqjlVoApi:clearCell(cInfo)
                end

                self:updateCellInfoPanel(cInfo, true)

            end
        end
        local cacheTb,taskInfo=acZqjlVoApi:sendCacheData()
        -- if needCostEnery then
        --     cacheTb.eneryNum=cacheTb.eneryNum-1
        -- end
        socketHelper:zqjl_addrwd(cInfo.pid, cacheTb, taskInfo, onRequestEnd)
    elseif cInfo.boxInfo and cInfo.boxInfo.canGetNum>0 then
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        local noCostItem=FormatItem(acCfg.spProp)[1]
        local needCostEnery=noCostItem.key~=cInfo.pid
        self:updateCellInfoPanel(cInfo)
        if acZqjlVoApi:getEneryNum()<1 and needCostEnery then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_cel_clk_enery"),30)
            do return end
        end
        -- 点击有次级产物
        local function getFun()
            local poolTb=cfg.productPool
            local cTb=FormatItem(acCfg[poolTb])
            local rix=math.random()
            local rNum=0
            for k,v in pairs(cTb) do
                rNum=rNum+v.num
                if rix<rNum then
                    return v
                end
            end
        end

        local state=acCfg.mergeProp[cInfo.pid].productState or 1
        local isSuccess,targetCell

        if acZqjlGuide and acZqjlGuide:isNewGuiding() then
            local clkCellTb = acZqjlGuide:getGuidCfg().clkCellTb

            if clkCellTb==nil then
                do return end
            end
            if clkCellTb[2] and clkCellTb[3] then
                isSuccess,targetCell=acZqjlVoApi:addCellByPosId(clkCellTb[2], clkCellTb[3], state)
            end
        elseif cInfo.pid == "p1701" then
            local nullNum=acZqjlVoApi:nullCellNum()
            if nullNum<5 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zqjl_no_space_tips5"),30)
                return
            end
            isSuccess = true
        else
            local getItem=getFun()
            isSuccess,targetCell=acZqjlVoApi:addCell(getItem.key, state)
        end
        if isSuccess==true then
            PlayEffect(audioCfg.hcgc_pop_props)
            if needCostEnery then
                local curEneryNum=acZqjlVoApi:getEneryNum()
                acZqjlVoApi:setEneryNum(curEneryNum-1) --消耗能量
                acZqjlVoApi:addCostEnery()
            end
            if cInfo.pid == "p1701" then
                cInfo.boxInfo.canGetNum=0
                cInfo.boxInfo.maxGetNum=nil
                acZqjlVoApi:clearCell(cInfo)
                for i=1,5 do
                    local getItem2=getFun()
                    local isOk,tCell=acZqjlVoApi:addCell(getItem2.key, state)
                    if isOk == true then
                        acZqjlVoApi:outPutEff(cInfo, tCell)
                    end
                end
                self:updateCellInfoPanel(cInfo, true)
                return
            end
            cInfo.boxInfo.canGetNum=cInfo.boxInfo.canGetNum-1 --次级产物数量
            cInfo.boxInfo.totalNum=(cInfo.boxInfo.totalNum or 0)+1
            -- 收获几个之后就消失了，没有产出cd
            if cfg.putProp and cInfo.boxInfo.canGetNum<1 then
                cInfo.boxInfo=nil
                acZqjlVoApi:checkEff(cInfo)
            elseif cInfo.boxInfo.maxGetNum==nil and cInfo.boxInfo.canGetNum<1 then
                acZqjlVoApi:clearCell(cInfo)
            elseif cfg.produceLimit and cInfo.boxInfo.canGetNum<1 then
                -- print("fjdslfjdslfjsdlfjds", cfg.pChangePid , cInfo.boxInfo.totalNum,cfg.produceLimit, cfg.pChangePid)
                    if cfg.pChangePid then
                        if cInfo.boxInfo.totalNum>=cfg.produceLimit then
                            acZqjlVoApi:clearCell(cInfo)
                            cInfo.pid=cfg.pChangePid
                            cInfo.state=1
                            acZqjlVoApi:addDragCell(cInfo)
                        end
                    else
                        acZqjlVoApi:clearCell(cInfo)
                    end
                else
            end
            acZqjlVoApi:outPutEff(cInfo, targetCell)
            self:updateCellInfoPanel(cInfo, true)

        end
    elseif cfg.speedUp then
        self:speedCell(cfg.speedUp)
        acZqjlVoApi:clearCell(cInfo)
    else
        self:updateCellInfoPanel(cInfo)
    end
end

function acZqjlDialog:speedCell(speedNum)
    local cellTb=acZqjlVoApi:getCellList()
    for k,v in pairs(cellTb) do
        -- 所有宝箱类如果未到积累上限，走计时恢复
        -- print("box....", v.pid, v.boxInfo and v.boxInfo.canGetNum)
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        local cfg=acCfg.mergeProp[v.pid]
        if v.boxInfo and v.boxInfo.maxGetNum and v.boxInfo.canGetNum<v.boxInfo.maxGetNum then
            if v.boxInfo.curCd==nil then
                v.boxInfo.curCd=cfg.productCd[v.boxInfo.getNum] --产出次级产物cd
                v.boxInfo.curAdd=cfg.productAdd[v.boxInfo.getNum]
            end
            v.boxInfo.curCd=v.boxInfo.curCd-speedNum
            
            local function callFun()
                if v.boxInfo.curCd<1 then
                    v.boxInfo.canGetNum=math.min(v.boxInfo.canGetNum+v.boxInfo.curAdd, v.boxInfo.maxGetNum)
                    v.boxInfo.getNum=v.boxInfo.getNum+1 --当前第几次收获

                    if v.boxInfo.getNum>#cfg.productCd then
                        v.boxInfo.getNum=1
                    end

                    if v.boxInfo.canGetNum<v.boxInfo.maxGetNum then
                        v.boxInfo.curCd=v.boxInfo.curCd+cfg.productCd[v.boxInfo.getNum] --产出次级产物cd
                        v.boxInfo.curAdd=cfg.productAdd[v.boxInfo.getNum]
                    else
                        v.boxInfo.curCd=nil
                        v.boxInfo.curAdd=0
                    end
                end
            end
            while v.boxInfo.curCd and v.boxInfo.curCd<1 do
                callFun()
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
                    acZqjlVoApi:checkEff(cInfo)
                end
            end
        elseif v.boxInfo and v.boxInfo.clockSp then
            v.boxInfo.curCd=nil
            v.boxInfo.curAdd=0
            v.boxInfo.clockSp:removeFromParentAndCleanup(true)
            v.boxInfo.clockSp=nil
        end

        acZqjlVoApi:checkEff(v)
    end
end

-- 播放解锁动画
function acZqjlDialog:unlockEffFun(unlockCells)
    for k,v in pairs(unlockCells) do
        acZqjlVoApi:delHideCell(v, true)
    end
     acZqjlVoApi:refreshCellBkg()

     acZqjlVoApi:sendCacheData(true)

end

function acZqjlDialog:initBtnList()
    local state=-1
    
    if state==0 then
        return
    end
    local btnBkg=G_addSp(self.bgLayer, ccp(0,0), "hggc_bottomBkg.png", {anchorCcp=ccp(0,0), childNum=2, opacity=0} )
    self.btnBkg=btnBkg
    local sy=G_getH(btnBkg)*0.5

    local over1=acZqjlVoApi:task1_isOver()
    local over2=acZqjlVoApi:task2_isOver()
    local isHideTask=over1==true and over2==true
    local len=4
    if isHideTask==true then
        len=len-1
    end

    local sx=G_getCenterSx(G_SW, 120, len, 30)

   

    if isHideTask==false then
        local function taskFun()
            
            local over1=acZqjlVoApi:task1_isOver()
            local over2=acZqjlVoApi:task2_isOver()
            local isHideTask=over1==true and over2==true
            if isHideTask==true then
                do return end
            end
            acZqjlVoApi:showTaskPanel(self.layerNum, nil, self.unlockEffFun)
            
        end
        local btn=G_addSp(btnBkg, ccp(sx, 20), "acZqjlBtnBkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=2, callFun=taskFun})
        G_addSp(btn, G_getC(btn), "acZqjlBtn_task.png", {anchorCcp=ccp(0.5,0.4)})
        G_addLb(btnBkg, ccp(sx,23), getlocal("hcgc_main_btn_lb1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
        sx=sx+150
        self.taskBtn=btn
    end

    if state==1 then
        return
    end

    local function shopFun()
        acZqjlVoApi:hideShopIcon()
        acZqjlVoApi:showShopPanel(self.layerNum)
    end
    local btn=G_addSp(btnBkg, ccp(sx, 20), "acZqjlBtnBkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=2, callFun=shopFun})
    G_addSp(btn, G_getC(btn), "acZqjlBtn_shop.png", {anchorCcp=ccp(0.5,0.4)})
    G_addLb(btnBkg, ccp(sx,23), getlocal("hcgc_main_btn_lb2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    self.shopBtn=btn
    sx=sx+150

    local function bagFun()
       
        acZqjlVoApi:showBagPanel(self.layerNum)
    end
    local storeBtn=G_addSp(btnBkg, ccp(sx, 20), "acZqjlBtnBkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=2, callFun=bagFun})
    G_addSp(storeBtn, G_getC(storeBtn), "acZqjlBtn_bag.png", {anchorCcp=ccp(0.5,0.4)})
    G_addLb(btnBkg, ccp(sx,23), getlocal("hcgc_main_btn_lb3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    local btnW=G_getW(storeBtn)
    local btnH=G_getH(storeBtn)
    self.bagBtnRect={x=sx-btnW*0.5, y=0, w=btnW, h=btnH}
    sx=sx+150

    self:addBag2Icon()
end

function acZqjlDialog:addBag2Icon()
    -- 新手的时候，前期不显示按钮会未初始化
    if self.btnBkg==nil then
        return
    end
    local btnBkg=self.btnBkg
    local bagTb2=acZqjlVoApi:getBag2()
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=acZqjlVoApi:getDragCellData()
    local over1=acZqjlVoApi:task1_isOver()
    local over2=acZqjlVoApi:task2_isOver()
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
        local addSuccess=acZqjlVoApi:nullCellNum()>0

        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zqjl then
                local addSuccess,cInfo=acZqjlVoApi:addCell(bagTb2[1])
                cInfo.dragSp:setPosition(bkgX+self.bagBtnRect.x+150, self.bagBtnRect.y+self.bagBtnRect.h*0.5-(bkgY-bkgH))
                acZqjlVoApi:refreshData(sData.data.zqjl)
                acZqjlVoApi:outPutEff_bag(cInfo, self.bagBtnRect)
                
                table.remove(bagTb2, 1)

                if bagTb2[1] then
                    self.bagSp:initWithSpriteFrameName("zqjl_icon_"..bagTb2[1]..".png")
                    self.bagSpBkg:initWithSpriteFrameName("acZqjlBtnBkg2.png")
                else
                    self.bagSpBkg:initWithSpriteFrameName("acZqjlBtnBkg.png")
                    self.bagSp:removeFromParentAndCleanup(true)
                    self.bagSp=nil
                    -- if self.bagEff then
                    --     self.bagEff:stopAllActions()
                    --     self.bagEff:removeFromParentAndCleanup(true)
                    --     self.bagEff=nil
                    -- end
                end

               
            end
        end
        if addSuccess==true then
            local tb, taskInfo=acZqjlVoApi:sendCacheData()
            socketHelper:zqjl_usep(bagTb2[1], tb, taskInfo, onRequestEnd)
        end
    end
    if self.bagSpBkg==nil then
        self.bagSpBkg=G_addSp(self.btnBkg, ccp(sx, 65), "acZqjlBtnBkg.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=getFun})
    end
    if bagTb2[1] then
        self.bagSpBkg:initWithSpriteFrameName("acZqjlBtnBkg2.png")
    else
        self.bagSpBkg:initWithSpriteFrameName("acZqjlBtnBkg.png")
        if self.bagEff then
            self.bagEff:stopAllActions()
            self.bagEff:removeFromParentAndCleanup(true)
            self.bagEff=nil
        end
    end
    
    if bagTb2[1] and self.bagSp==nil then
        self.bagSp=G_addSp(self.btnBkg, ccp(sx, 66), "zqjl_icon_"..bagTb2[1]..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=getFun})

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

        -- self.bagEff=G_addOneEff(self.bagSpBkg, ccp(G_getW(self.bagSpBkg)*0.5, G_getH(self.bagSpBkg)*0.5+30), 14, "hcgc_bagEff", {delay=0.05, anchorCcp=ccp(0.5,0.5), isblend=false})
    elseif bagTb2[1] and self.bagSp~=nil then
        self.bagSp:initWithSpriteFrameName("zqjl_icon_"..bagTb2[1]..".png")
    end
end


function acZqjlDialog:startGuid1()
    local cfg=acZqjlGuide:getGuidCfg()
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

        -- self.guidMaskSp=G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 60), {anchorCcp=ccp(0,1), childNum=100, layerNum=self.layerNum+1, touchNum=10, opacity=200} )
        self.clkCidTb=cfg.cellTb
        local allCellTb=acZqjlVoApi:getCellList()
        local cInfo1=allCellTb[cfg.cellTb[1]]
        local pos1=ccp(cInfo1.sx+cInfo1.cw, cInfo1.sy)
        local cInfo2=allCellTb[cfg.cellTb[2]]
        local pos2=ccp(cInfo2.sx+cInfo2.cw, cInfo2.sy)

        self.guidArrowSp=G_addSp(self.bgLayer, pos1, "hggc_handle.png", {anchorCcp=ccp(0.5,0.5), childNum=acZqjlVoApi:getAllChildNum()+1000, opacity=200} )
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

        local guidCfg=acZqjlGuide:getGuidCfg()
        local clkId=guidCfg.clkCellTb[1]
        local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=acZqjlVoApi:getDragCellData()
        local j,i=acZqjlVoApi:getHLById(clkId)
        local cx=(j-1)*cw
        local cy=(i-1)*cw
        local sx=cx+bkgX
        local sy=bkgY-bkgH+cy

        self.guidArrowSp_clk=G_addSp(self.bgLayer, ccp(sx+cw,sy), "hggc_handle.png", {anchorCcp=ccp(0.5,0.5), opacity=200, childNum=acZqjlVoApi:getAllChildNum()+1000} )
        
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

function acZqjlDialog:guidNext()
    if acZqjlGuide and acZqjlGuide:isNewGuiding() then
    else
        do return end
    end
    acZqjlGuide:toNextStep()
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
    if acZqjlGuide and acZqjlGuide:isNewGuiding() and (acZqjlGuide:isInHCStep()==true or acZqjlGuide:isInCLKStep()==true) then
        local function callFun()
            self:startGuid1()
        end
        E_dealyFun(self.bgLayer, 0.5, callFun)
    end
end