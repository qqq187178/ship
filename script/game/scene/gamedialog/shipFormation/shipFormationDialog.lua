
shipFormationDialog=commonDialog:new()

function shipFormationDialog:new(layerNum,openType)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.redPointTb = {}
    self.openType = openType  --是否直接打开部署生产会
    --新增
    G_ap("public/shipFormation/shipFormationEff")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    G_ap("public/shipFormation/shipFormationLine")

    return nc
end

function shipFormationDialog:initFunctionTb()
 
    local function callBack1()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            --舰队编制
            shipFormationVoApi:showPlanMainDialog(self.layerNum + 1)
    end

    local function callBack2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --舰队编制
        -- shipFormationVoApi:showFMProduceDialog(self.layerNum + 1)
        --宝石拼合
        -- shipFormationVoApi:showFMMergeGemDialog(self.layerNum + 1)
        --商店
        if(otherGuideMgr.isGuiding) then
            return
        end
        shipFormationVoApi:showFMProduceDialog(self.layerNum + 1)
    end

    local function callBack3()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --宝石挖掘
        crazytankMineVoApi:main(self.layerNum + 2)
    end

    self.functionTb={
        {icon="ship_fm_jdbz.png",nameKey="sample_build_name_125",callBack=callBack1},    ----舰队编制
        {icon="ship_fm_bshy.png",nameKey="ship_formation_pm_1",callBack=callBack2},                     --部署会议
        {icon="ship_fm_bswj.png", nameKey="ship_formation_pm_2",callBack=callBack3},              --宝石挖掘
    }
    if shipArcVoApi:checkSysOpen(false) == true then -- 战舰档案
        local function callBack4()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            local function callBack()
            end
            shipArcVoApi:showMainDialog(self.layerNum+1, callBack)
        end
        table.insert(self.functionTb, {icon="ship_fm_zjda.png", nameKey="ship_formation_pm_3",callBack=callBack4})
    end

    local playerLV = playerVoApi:getPlayerLevel()
    if self.openType then
        if self.openType == "bssc" then --打开部署生产会
            shipFormationVoApi:showFMProduceDialog(self.layerNum + 1)
        elseif self.openType == "planMain" then --打开部署会议
            shipFormationVoApi:showPlanMainDialog(self.layerNum + 1)
        elseif self.openType == "bswj" then --宝石挖掘
            crazytankMineVoApi:main(self.layerNum + 2)
        end
    end

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "refreshRed" then     
                self:refreshRedPoint()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)
end

--设置对话框里的tableView
function shipFormationDialog:initTableView()
    base.commonDialogOpened_WeakTb["shipFormationDialog"]=self
    self:initFunctionTb()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 75), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=6, opacity=0})

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.tvH=G_SH-75
    G_addSp_noPlist(self.bgLayer, "public/shipFormation/ship_fm_mbg.jpg", ccp(0, self.tvH), {anchorCcp=ccp(0, 1), childNum=0})

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv, 5)

    G_addSp_noPlist(self.bgLayer, "public/shipFormation/ship_fm_f_s.png", ccp(G_SW/ 2,0), {anchorCcp=ccp(0.5,0), childNum=0})
    self:refreshRedPoint()

    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==206)then
        otherGuideMgr:toNextStep()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function shipFormationDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 970
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local function onSelectAll(a,b,tag)
            if(checkTvScroll() == false)then
                do return end
            end

            if self.functionTb[tag] and self.functionTb[tag].callBack then
                self.functionTb[tag].callBack()
            end
        end

        local function infoFun(a,b,tag)
            if(checkTvScroll() == false)then
                do return end
            end
            
            if self.functionTb[tag] and self.functionTb[tag].callBack2 then
                self.functionTb[tag].callBack2()
            end
        end

        local sy=cellH
        local posTb={ccp(320, sy-130), ccp(165, sy-360.5), ccp(474.5, sy-360.5), ccp(320, sy-558), ccp(474.5, sy-558), ccp(320, sy-850)}
        for i=1,SizeOfTable(self.functionTb) do
            local bkgSp=G_addSp(cell, posTb[i], self.functionTb[i].icon, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=onSelectAll, tag=i})
            local bkgW=G_getW(bkgSp)
            local bkgH=G_getH(bkgSp)

            local nameStr=getlocal(self.functionTb[i].nameKey)
            local nameBg = G_addSp(bkgSp,ccp(bkgW - 8, 21),"ship_fm_ml_f.png",{anchorCcp=ccp(1,0), layerNum=self.layerNum, callFun=infoFun, tag=i})
            G_addWrapLb(nameBg, ccp(G_getW(nameBg) - 38,G_getH(nameBg)/2), nameStr, G_getLS(24,20), bkgW, {anchorCcp=ccp(1,0.5), lbType="right"})
            local red = G_addRedPointSp(bkgSp)
            red:setAnchorPoint(ccp(1,1))
            red:setPosition(ccp(bkgW - 5, bkgH - 5))
            self.redPointTb[i] = red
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

function shipFormationDialog:refreshRedPoint()
    for k,v in pairs(self.redPointTb) do
        if k == 2 then  --部署会议
            v:setVisible(shipFormationVoApi:isShowProduceBuildIcon(3) or shipFormationVoApi:isShowProduceBuildIcon(4,1) or shipFormationVoApi:isShowProduceBuildIcon(4,2))
        elseif k == 3 then  --宝石挖掘
            v:setVisible(shipFormationVoApi:getGiftRedPoint())
        else
            v:setVisible(false)
        end
    end
end 

function shipFormationDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/shipFormation/shipFormationEff")
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    G_rp("public/shipFormation/shipFormationLine")
    G_rj("public/shipFormation/ship_fm_mbg.jpg")
    G_rj("public/shipFormation/ship_fm_f_s.png")
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
    self=nil
end




