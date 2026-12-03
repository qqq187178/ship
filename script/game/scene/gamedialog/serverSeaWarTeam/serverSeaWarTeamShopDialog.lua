-- 海域争霸商店界面
serverSeaWarTeamShopDialog=commonDialog:new()

function serverSeaWarTeamShopDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end


function serverSeaWarTeamShopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function serverSeaWarTeamShopDialog:dispose()
    G_displayAllCommonDialog()
    base:removeFromNeedRefresh(self)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    G_rp("public/supplyShop/supplyShopImages")
end

function serverSeaWarTeamShopDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function serverSeaWarTeamShopDialog:tick()
    if self.pauseTick == true then
        do return end
    end
    if self.leftTimeLb then
        local leftTime = serverSeaWarTeamVoApi:getShopRefreshLeftTime()
        if leftTime <= 0 then
            self.pauseTick = true
            base:setNetWait()
            serverSeaWarTeamVoApi:refreshShopResetTime()
            self:refresh()
            base:cancleNetWait()
            self.pauseTick = false
        end
        self.leftTimeLb:setString(getlocal("serverSeaWarTeam_shop_time",{GetTimeStrForDayAndFleetSlot(leftTime)}))
    end
end

function serverSeaWarTeamShopDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=G_addScale9Sp(self.bgLayer, ccp(0,0), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=9, opacity=0} )  
    local bkgSp=G_addSp_noPlist(self.contentBg, "public/serverSeaWarTeam/sswt_shopBkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local function showInfoHandler()
        local td=smallDialog:new()
        local tabStr = {}
        table.insert(tabStr, "")
        for i=2,1,-1 do
            table.insert(tabStr, getlocal("serverSeaWarTeam_shop_info"..i, {serverSeaWarTeamVoApi:getCfg("shopRefreshDays")}))
        end
        table.insert(tabStr, "")
        local colorTb = {nil,nil,nil,nil,nil,nil,nil,nil,nil}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,colorTb)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-35, G_SH-105), "", "new_info_btn.png","new_info_btn_down.png", showInfoHandler, {anchorCcp=ccp(0.5,0.5)})

    self.leftTimeLb = G_addWrapLb(self.contentBg, ccp(235, G_SH-120), "", G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), lbType="left", lbTypeV="center"})
    G_addWrapLb(self.contentBg, ccp(265, G_SH-235), getlocal("serverSeaWarTeam_shop_desc"), G_getLS(20,16), 350, {anchorCcp=ccp(0,0.5)})
    
    G_addItem(self.contentBg, self.layerNum, ccp(500, G_SH-320), 35, serverSeaWarTeamVoApi:getCoinItem(), {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
    self.coinNumLb = G_addLb(self.contentBg, ccp(510, G_SH-320), serverSeaWarTeamVoApi:getCoinNum(), 22, {anchorCcp=ccp(0,0.5)})

    self.tvCellH=190
    self.cfg=serverSeaWarTeamVoApi:getCfg("shopList")
    self.tvLen=math.ceil(SizeOfTable(self.cfg)/4)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80-G_getH(bkgSp)),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    base:addNeedRefresh(self)
end

function serverSeaWarTeamShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, self.tvCellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellH=self.tvCellH
        local cfg = self.cfg
        for i=1,4,1 do
            local centerX = 160*i-80
            local index=idx*4+i
            local key = "i"..index
            local curCfg = cfg[key]

            if curCfg == nil then
                return cell
            end
            G_addSp(cell,ccp(centerX,cellH/2),"supplyShop_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
            local cellItem = FormatItem(curCfg.r)[1]

            local iconSize= 80
            local iconSp = G_getItemIcon(cellItem,iconSize,true,self.layerNum)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(centerX,cellH/2+15)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp, 2)

            if cellItem.type == "p" then
                G_showPropDetail2(cellItem.key,iconSp,nil,nil,self.layerNum,nil,-326, nil, -(self.layerNum - 1) * 20 - 3)
            end

            -- 道具数量
            G_addLb(cell, ccp(iconSp:getPositionX()+iconSize*0.5-5, iconSp:getPositionY()-iconSize*0.5+5), "x"..cellItem.num, 20, {anchorCcp=ccp(1,0), childNum=3})

            local costNum = curCfg.cost
            local function buyFunc()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    -- 天梯科技处理
                    if curCfg.warTech then
                        local canBuy = warTechVoApi:checkCanBuy(curCfg.warTech)
                        if canBuy == false then
                            do return end
                        end
                    end

                    if costNum > serverSeaWarTeamVoApi:getCoinNum() then
                        do return end
                    end

                    local function sureToBuy(selectNum)
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{cellItem.name}),28)
                                self:refresh()
                                if sData.data.reward then
                                    FormatItem2(sData.data.reward, true, true)
                                end
                            end
                        end
                        socketHelper:serverSeaWarShopBuy(requestCallBack,key,selectNum)
                    end

                    local params = {} -- newSmall的基础参数
                    params.layerNum = self.layerNum + 1
                    params.titleStr = " "
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true

                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = sureToBuy
                    params.dataTb.item = cellItem
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                    params.dataTb.selectMax = math.min(serverSeaWarTeamVoApi:getShopLeftNum(key), math.floor(serverSeaWarTeamVoApi:getCoinNum()/costNum)) 
                    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                    params.dataTb.costItem = { pic = serverSeaWarTeamVoApi:getCoinItem().pic, num = curCfg.cost, scale = 0.35}
                    G_showSelectNumNewSD(params)
                end
            end
            
            local btn,btnmenu,btnlb = G_addBtn(cell,self.layerNum,ccp(centerX,0),""..costNum,"seaWar_shop_cellBtn.png","seaWar_shop_cellBtn.png",buyFunc,{touchNum=3,anchorCcp=ccp(0.5,0)})
            
            G_addSp(cell,ccp(centerX-40,18),serverSeaWarTeamVoApi:getCoinItem().pic,{scale=0.35, anchorCcp=ccp(0.5,0.5)})
            if curCfg.limit then
                local curTimes = serverSeaWarTeamVoApi:getShopLeftNum(key)
                local lb = G_addLb(cell,ccp(centerX,cellH/2-40),curTimes.."/"..curCfg.limit,18,{anchorCcp=ccp(0.5,0.5)})
                if curTimes <= 0 then
                    btn:setEnabled(false)
                    lb:setColor(G_ColorRed)
                end
            end
            
            if costNum > serverSeaWarTeamVoApi:getCoinNum() then
                btnlb:setColor(G_ColorRed)
                btn:setEnabled(false)
            end
        end
        
        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function serverSeaWarTeamShopDialog:refresh()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.coinNumLb then
        self.coinNumLb:setString(serverSeaWarTeamVoApi:getCoinNum())
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

