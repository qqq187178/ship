acZqjlShopPanel = smallDialog:new()
function acZqjlShopPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 660

    return nc
end


function acZqjlShopPanel:dispose()
    if acZqjlGuide:isStep15()==true then
        acZqjlGuide:toNextStep()
    end
    base:removeFromNeedRefresh(self)
    self.thisW = nil
    self.thisH = nil
    self.sTime=nil
end

function acZqjlShopPanel:init(layerNum)
    self.sTime=base.serverTime
    self.layerNum = layerNum

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acZqjlBkg.png", CCRect(270, 140, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_btn_lb2"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, cfg, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
    if acZqjlGuide:isStep14()==true then
        acZqjlGuide:toNextStep()
    end
end

function acZqjlShopPanel:getTvH()
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.shopList
    local len=0
    -- for k,v in pairs(cfg[3]) do
    --     if v.unlockType==1 and v.unlockValue>acZqjlVoApi:getCurTask1Idx() then
    --     else
    --         len=len+1
    --     end
    -- end
    local sh=800+math.ceil(len/3)*180
    return sh
end

--设置对话框里的tableView
function acZqjlShopPanel:initTableView()
    base:addNeedRefresh(self)
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.shopList
    self.tvW=self.thisW
    self.tvH=self:getTvH()
    -- local function callFun(cell,idx,cellH)
    --     self:tvHandler(cell,idx,cellH)
    -- end
    -- local function callFun2(isMoved)
    --     self.isMoved = isMoved
    -- end
    -- self.tv = G_addTv(self.bgLayer, ccp(0,15), self.layerNum, CCSizeMake(self.tvW, self.thisH-70), callFun, callFun2, self.tvH, 1)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW, self.thisH-70),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,15))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
end


function acZqjlShopPanel:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
       return  CCSizeMake(self.tvW, self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:tvHandler(cell, idx, self.tvH)
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acZqjlShopPanel:tvHandler(cell,idx,cellH)
    local shopInfo1,shopInfo2,shopInfo3=acZqjlVoApi:getShopTb()
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.shopList
    local iw=80
    local cw=iw+10
    local ch=180
    local sy=cellH
    local lNum=3

    local function addCell(pid)
        local isSuccess=acZqjlVoApi:addCell(pid)
        print("add.....", pid)
        if isSuccess==true then
            self:close()
        end
    end

    -- costType 使用代币类型 1钻石 2资源
    local function addCardFun(sx, iy, pid, curNum, limitNum, costNum, costType, shopIdx, itemIdx)
        local itemBkg=G_addSp(cell, ccp(sx, iy), "acZqjl_shopCellBkg.png", {anchorCcp=ccp(0.5,0)})
        local cx=G_getW(itemBkg)*0.5
        print("sdfdsf", pid)
        G_addSp(itemBkg, ccp(cx, G_getH(itemBkg)*0.5+20), "zqjl_icon_"..pid..".png", {anchorCcp=ccp(0.5,0.5)})

        if limitNum<999999999 then
            G_addLb(itemBkg, ccp(cx,56), curNum.."/"..limitNum, 22, {anchorCcp=ccp(0.5,0.5)})
        end

        local nameStr=getlocal("zqjl_item_name_"..pid)
        local function buyFun(tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        acZqjlVoApi:refreshData(sData.data.zqjl)
                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)

                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_shop_buy_success"),30)
                    end
                end
                local function buyFun()
                    local c1,c2
                    if costType==1 then
                        c1=costNum
                    else
                        c2=costNum
                    end
                    socketHelper:zqjl_buy(shopIdx, itemIdx, c1, c2, onRequestEnd)
                end
                if costNum==0 then
                    buyFun()
                elseif costType==1 then
                    local str=getlocal("hcgc_shop_cost_tips", {costNum, nameStr})
                    smallDialog:showSureAndCancle("acZqjlBkg.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(270, 140, 1, 1),buyFun,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
                else
                    local str=getlocal("acZqjl_shop_cost_tips2", {costNum, nameStr})
                    smallDialog:showSureAndCancle("acZqjlBkg.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(270, 140, 1, 1),buyFun,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
                end
            end
        end

        local function infofun()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                acZqjlVoApi:showCellInfoPanel(self.layerNum, pid)
            end
        end
        local buyBtn=G_addBtn(itemBkg, self.layerNum, ccp(G_getW(itemBkg)-25, G_getH(itemBkg)-25), "", "new_info_btn.png","new_info_btn_down.png", infofun, {anchorCcp=ccp(0.5,0.5)})

        if curNum<1 then
            G_addSp(itemBkg, ccp(cx, 0), "acZqjl_shopBuyBtn2.png", {anchorCcp=ccp(0.5,0)})
            G_addLb(itemBkg, ccp(cx,20), getlocal("hcgc_shop_gq"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
        else
            local fColor=nil
            local btn=G_addBtn(itemBkg, self.layerNum, ccp(cx, 0), "", "acZqjl_shopBuyBtn.png","acZqjl_shopBuyBtn.png", buyFun, {anchorCcp=ccp(0.5,0), tag=k})

            if costNum>0 then
                if costType==1 then
                    if playerVoApi:getGems()<costNum then
                        fColor=G_ColorRed
                    end
                    G_addSp(itemBkg, ccp(cx-5, 20), "IconGold.png", {anchorCcp=ccp(1,0.5)})
                else
                    if acZqjlVoApi:getSp2Num()<costNum then
                        fColor=G_ColorRed
                    end
                    G_addSp(itemBkg, ccp(cx, 20), "zqjl_icon_sp2.png", {anchorCcp=ccp(1,0.5), scale=0.4})
                end
            end
            if costNum==0 then
                G_addSp(itemBkg, ccp(G_getW(itemBkg), 25), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,0), scale=0.5})
                G_addLb(itemBkg, ccp(cx,20), getlocal("daily_lotto_tip_2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
            else
                G_addLb(itemBkg, ccp(cx-2,20), FormatNumber(costNum), 20, {anchorCcp=ccp(0,0.5), fColor=fColor})
            end
            
            if fColor~=nil then
                btn:setEnabled(false)
            end
        end
    end

    -- shop1
    local conH=ch*math.ceil(#cfg[1]/lNum)+40+15
    local iconBkg = G_addScale9Sp(cell, ccp(self.tvW*0.5, sy), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, conH), {anchorCcp=ccp(0.5, 1)})
    local titleBkg=G_addScale9Sp(iconBkg, ccp(0, G_getH(iconBkg)), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 35), {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleBkg, G_getC(titleBkg), getlocal("hcgc_shop_title1"), 22, G_getW(titleBkg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- G_addSp(cell, ccp(self.tvW*0.5, sy), "newUI_line2.png", {anchorCcp=ccp(0.5,0.5), scaleX=self.thisW/622})
    -- G_addLb(cell, ccp(self.tvW*0.5, sy), getlocal("hcgc_shop_title1"), 22, {anchorCcp=ccp(0.5,0.5)})
    self.refreshLb1=G_addLb(cell, ccp(self.tvW-35, sy-17), "", 20, {anchorCcp=ccp(1,0.5)})

    local itemW1=150
    local midW1=30
    local len1=3
    local fx=G_getCenterSx(self.thisW, itemW1, len1, midW1)

    for k,v in pairs(cfg[1]) do
        local sx=fx+(k-1)*(itemW1+midW1)
        local iy=sy-40-ch*math.ceil(k/lNum)
        local item=FormatItem(v.r)[1]

        addCardFun(sx, iy, item.key, v.limit-(shopInfo1.s[k] or 0), v.limit, (v.costGems or v.costRes)[1], v.costGems and 1 or 2, 1, k)
    end

    local function refreshFun()
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        local costGem=acCfg.shop2RefreshCost

        local function buyFun()
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    acZqjlVoApi:refreshData(sData.data.zqjl)
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    self.sTime=base.serverTime

                    -- local diffGems = playerVoApi:getGems()-costGem
                    -- playerVoApi:setValue("gems",diffGems)
                end
            end
            local cacheTb,taskInfo=acZqjlVoApi:sendCacheData()
            socketHelper:zqjl_rfshop(costGem, cacheTb, onRequestEnd)
        end
        local function callCloseFun()
                    self:close()
                end
        G_checkGem(costGem,getlocal("hcgc_shop_refresh",{costGem}),self.layerNum,buyFun,callCloseFun,"acZqjlBkg.png")
    end
    -- shop2
    sy=sy-conH-15
    conH=ch*math.ceil(SizeOfTable(shopInfo2.s or {})/lNum)+40+15
    local iconBkg = G_addScale9Sp(cell, ccp(self.tvW*0.5, sy), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, conH), {anchorCcp=ccp(0.5, 1)})
    local titleBkg=G_addScale9Sp(iconBkg, ccp(0, G_getH(iconBkg)), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 35), {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleBkg, G_getC(titleBkg), getlocal("hcgc_shop_title2"), 22, G_getW(titleBkg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- G_addSp(cell, ccp(self.tvW*0.5, sy), "newUI_line2.png", {anchorCcp=ccp(0.5,0.5), scaleX=self.thisW/622})
    -- G_addLb(cell, ccp(self.tvW*0.5, sy), getlocal("hcgc_shop_title2"), 22, {anchorCcp=ccp(0.5,0.5)})

    self.refreshLb2=G_addLb(cell, ccp(self.tvW-50, sy-17), "", 20, {anchorCcp=ccp(1,0.5)})
    G_addBtn(cell, self.layerNum, ccp(self.tvW-5, sy-17), "", "hcgc_refreshBtn.png","hcgc_refreshBtn.png", refreshFun, {anchorCcp=ccp(1,0.5)})

    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local maxNum=acCfg.shopList[2][1].limit
    for k,v in pairs(shopInfo2.s) do
        local sx=fx+((k-1)%3)*(itemW1+midW1)
        local iy=sy-40-ch*math.ceil(k/lNum)
        addCardFun(sx, iy, v[1], maxNum-v[5], maxNum, v[4], v[3], 2, k)
    end
    -- sy=sy-30-180*2

    -- -- shop3
    -- local len=0
    -- for k,v in pairs(cfg[3]) do
    --     if shopInfo3.s[k]~=-1 then
    --         len=len+1
    --     end
    -- end
    -- if len<1 then
    --     do return end
    -- end

    -- sy=sy-conH-15
    -- conH=ch*math.ceil(len/lNum)+40+15
    -- local iconBkg = G_addScale9Sp(cell, ccp(self.tvW*0.5, sy), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, conH), {anchorCcp=ccp(0.5, 1)})
    -- local titleBkg=G_addScale9Sp(iconBkg, ccp(0, G_getH(iconBkg)), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 35), {anchorCcp=ccp(0, 1)})
    -- G_addWrapLb(titleBkg, G_getC(titleBkg), getlocal("hcgc_shop_title2"), 22, G_getW(titleBkg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- local ixs=0
    -- for k,v in pairs(cfg[3]) do
    --     if shopInfo3.s[k]==-1 then
    --         break
    --     end

    --     ixs=ixs+1
    --     local sx=fx+((ixs-1)%3)*(itemW1+midW1)
    --     local iy=sy-40-ch*math.ceil(ixs/lNum)
    --     local item=FormatItem(v.r)[1]
    --     local buyCount=shopInfo3.s[k] or 0

    --     local costType=1
    --     local costNum=0
    --     if v.costRes then
    --         costType=2
    --         costNum=v.costRes[math.min(buyCount+1, #v.costRes)]
    --         G_addSp(cell, ccp(sx+5, iy+40), "zqjl_icon_sp2.png", {anchorCcp=ccp(1,0), scale=0.5})
    --     else
    --         costType=1
    --         costNum=v.costGems[math.min(buyCount+1, #v.costGems)]
    --         G_addSp(cell, ccp(sx-5, iy+40), "IconGold.png", {anchorCcp=ccp(1,0)})
    --     end

    --     addCardFun(sx, iy, item.key, 999999999, 999999999, costNum, costType, 3, k)

    -- end

end

function acZqjlShopPanel:getTime()
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfg=acCfg.shop2Refresh
    local curTime=base.serverTime-G_getWeeTs(base.serverTime)
    for k,v in pairs(cfg) do
        local time=v*3600
        if curTime<time then
            return time-curTime
        end
    end
    
    return 24*3600-curTime
end

function acZqjlShopPanel:tick()
    if self.refreshLb1 and self.refreshLb2 then
        local shopInfo1,shopInfo2,shopInfo3=acZqjlVoApi:getShopTb()

        local time1=24*3600-(base.serverTime-G_getWeeTs(base.serverTime))
        local timeStr1=GetTimeStrWithMinUnit(time1)
        self.refreshLb1:setString(timeStr1)

        local time2=self:getTime()
        local timeStr2=GetTimeStrWithMinUnit(time2)
        self.refreshLb2:setString(timeStr2)

        -- 如果计时结束，请求服务器，刷新数据
        if G_getWeeTs(base.serverTime)~=G_getWeeTs(self.sTime) then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    acZqjlVoApi:refreshData(sData.data.zqjl)
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    self.sTime=base.serverTime
                end
            end
            socketHelper:zqjl_refresh(onRequestEnd)
        end
    end
end



