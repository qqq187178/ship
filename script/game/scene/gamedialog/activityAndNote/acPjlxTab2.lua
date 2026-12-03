acPjlxTab2 = commonDialog:new()

function acPjlxTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.itemData={}

    return nc
end 

function acPjlxTab2:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end

function acPjlxTab2:initTableView()
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    local titlebgstr = "ac_pjlx_tab1_banner.png"
    if vo and vo.version >= 2 then 
        titlebgstr = "ac_pjlx_tab1_banner_v"..vo.version..".png"
         if  vo.version == 6 then
            titlebgstr = "ac_pjlx_tab1_banner_v5.png"
        end
    end
    local bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 210), titlebgstr, {anchorCcp=ccp(0.5,0.5), childNum=-10})

    --活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),18)
    acLabel:setAnchorPoint(ccp(0.5, 0))
    acLabel:setColor(ccc3(168, 236, 249))
    acLabel:setPosition(bkg:getContentSize().width/2, bkg:getContentSize().height/2 + 30)
    bkg:addChild(acLabel)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt - 86400)
    local timeLabel = GetTTFLabel(timeStr,18)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(ccc3(254, 254, 254))
    timeLabel:setPosition(ccp(bkg:getContentSize().width/2, bkg:getContentSize().height/2 + 5))
    bkg:addChild(timeLabel)

    local descStr = getlocal("ac_pjlx_tab2_des")
    G_addWrapLb(bkg, ccp(bkg:getContentSize().width/2, bkg:getContentSize().height/2), descStr, G_getLS(18,16), 550, {anchorCcp=ccp(0.5, 1), lbType="center"})

    local sy = G_VisibleSizeHeight - bkg:getContentSize().height /2 - 60

    G_addSp(bkg, ccp(bkg:getContentSize().width/2, bkg:getContentSize().height/2 - 60), "ac_pjlx_tab1_num_bg.png", {anchorCcp=ccp(0.5,0.5)})

    -- 两个代币图标
    local coinY = bkg:getContentSize().height/2 - 60
    local coinXTb = {150, 350}
    local coinCfg = cfg.scoreItem
    for k, v in pairs(coinCfg) do
        local itemKey = string.sub(v, 6)
        local pData = {pjlx={}}
        pData["pjlx"][itemKey]=1
        local itemInfo = FormatItem(pData)[1]
        self.itemData[k] = itemInfo
        local itemNum = vo["pjlx_"..itemKey]
        local itemIcon = G_addItem(bkg, self.layerNum, ccp(coinXTb[k], coinY), 50, itemInfo, {isNoBg=true,isHideInfoPanelNum =true})

        self["lb"..k] = G_addLb(bkg, ccp(itemIcon:getPositionX()+itemIcon:getContentSize().width, coinY), itemNum, 22)
    end

    sy = sy - 120
    local cellH = 130
    local len = #cfg.taskList3+3
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, len)

end

function acPjlxTab2:tvHandler(cell,idx,cellH)
    local vo = acPjlxVoApi:getAcVo()

    local bkgStr = idx < 3 and "ac_pjlx_tab2_cellBkg2.png" or "ac_pjlx_tab2_cellBkg1.png"
    if vo and vo.version >= 2 then 
        local vs = vo.version
        if vs == 6 then
            vs = 5
        end
        bkgStr = idx < 3 and "ac_pjlx_tab2_cellBkg1_v"..vs..".png" or "ac_pjlx_tab2_cellBkg2_v"..vs..".png"
    end
    local bkg = G_addScale9Sp(cell, ccp(G_VisibleSizeWidth / 2, cellH/2), bkgStr, CCRect(10,10,1,1), CCSizeMake(620,124), {anchorCcp=ccp(0.5,0.5)} )

    if idx == 0 then
        local taskStr = getlocal("ac_pjlx_task_des_1")
        G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, self.itemData[1])
        G_addWrapLb(bkg, ccp(170,cellH*0.5), taskStr, G_getLS(22,18), 400,{fColor=ccc3(221,221,221)})
        return
    elseif idx == 1 then
        local cfg = vo.acCfg.taskList1[4]
        local needNum = 5000000
        if cfg and cfg.num then
            needNum = cfg.num
        end
        local taskStr = getlocal("ac_pjlx_task_des_2",{FormatNumber(needNum)})
        G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, self.itemData[1])
        G_addWrapLb(bkg, ccp(170,cellH*0.5), taskStr, G_getLS(22,18), 400,{fColor=ccc3(221,221,221)})
        return
    elseif idx == 2 then
        local taskStr=getlocal("ac_pjlx_task_des_3", vo.acCfg.taskType2)
        G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, self.itemData[1])
        G_addWrapLb(bkg, ccp(170,cellH*0.5), taskStr, G_getLS(22,18), 400,{fColor=ccc3(221,221,221)})
        return
    end

    local cfg = vo.acCfg.taskList3[idx-2]
    local info = vo.tk.t3[idx-2] or {0,0}
    local canDrawNum = info[1]
    local needNum = cfg.num
    local curNum = info[2]
    local maxNum = cfg.limit

    if canDrawNum > maxNum - curNum then
        canDrawNum = maxNum - curNum
    end

    local taskStr = G_getTaskName(cfg.type,{needNum})
    local rd = FormatItem( cfg.r, true ,true)[1]
    G_addItem(bkg, self.layerNum, ccp(20,cellH*0.5), 100, rd, {isShowNum=true})
    G_addWrapLb(bkg, ccp(150,cellH*0.5), taskStr, G_getLS(22,18), 300,{fColor=ccc3(221,221,221)})

    local function btnHandler(a,b,tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true and sData.data.pjlx then
                G_dadian2("ac_pjlx_task_"..idx-2, canDrawNum)
                acPjlxVoApi:updateData(sData.data.pjlx) 
                FormatItem2(sData.data.pjlx.reward, true ,true)
                self:updateUI()
            end
        end
        socketHelper:pjlx_t3(idx-2,canDrawNum,realSwitchSubTab)
    end
    local function gotoHandler()
        G_goToDialog("gb",self.layerNum,true)
    end
    local function buyHandler()
        local function sureToBuy(selectNum)
            local function callFun()
                local function realSwitchSubTab(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret == true and sData.data.pjlx then
                        playerVoApi:setGems(playerVoApi:getGems() - selectNum * cfg.num)
                        acPjlxVoApi:updateData(sData.data.pjlx) 
                        FormatItem2(sData.data.pjlx.reward, true ,true)
                        self:updateUI()
                    end
                end
                socketHelper:pjlx_t3(1,selectNum,realSwitchSubTab)
            end
            G_checkGem(selectNum * cfg.num,getlocal("ac_jhxg_lb4",{selectNum * cfg.num}),self.layerNum,callFun)
    
        end
        acPjlxVoApi:showBuyHelpPropSD(self.layerNum+1, sureToBuy, rd, cfg.num, maxNum-curNum)
    end

    local posTb = ccp(bkg:getContentSize().width-10,cellH*0.5-20)
    local btn
    if cfg.type == "hf" then
        btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("buy"), "newUI_btn4.png", "newUI_btn4.png", buyHandler, {anchorCcp=ccp(1,0.5)})
    else
        if canDrawNum>0 then
            btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("ac_allianceshare_lab4",{canDrawNum}), "newUI_btn6.png", "newUI_btn6.png", btnHandler, {anchorCcp=ccp(1,0.5)})
        else
            btn=G_addBtn(bkg, self.layerNum, posTb, getlocal("ac_lighttower_tab1_btn2"), "newUI_btn5.png", "newUI_btn5.png", gotoHandler, {anchorCcp=ccp(1,0.5)})
        end
    end
    if acPjlxVoApi:isOver() == true or curNum >= maxNum then
        btn:setEnabled(false)
    end

    local str = getlocal("ac_redbagback_lb3",{maxNum-curNum,maxNum})
    G_addLb(bkg, ccp(bkg:getContentSize().width-80,cellH*0.5+30), str, 22, {anchorCcp=ccp(0.5,0.5)})
end

function acPjlxTab2:updateUI()
    local vo = acPjlxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end

            for i = 1, 2, 1 do
                if self["lb"..i] and tolua.cast(self["lb"..i],"CCLabelTTF") then
                    local itemKey = self.itemData[i].key
                    local itemNum = vo["pjlx_"..itemKey]
                    self["lb"..i]:setString(itemNum)
                end
            end
        end
    end
end

function acPjlxTab2:dispose()
    self.itemData = nil
    self.lb1 = nil
    self.lb2  =nil
    self.layerNum = nil
    self.parent = nil
    self.tv = nil
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end
