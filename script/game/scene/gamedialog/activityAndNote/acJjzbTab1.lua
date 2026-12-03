-- 分解
acJjzbTab1=commonDialog:new()

function acJjzbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acJjzbTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

function acJjzbTab1:init(layerNum,parent)
    self.doTick = false
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acJjzbTab1:initTableView()
    -- banner
    G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_jjzb_banner.jpg", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1, noTouch=true})

    local sy=G_SH-178
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acJjzbVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    local cfg = acJjzbVoApi:getAcCfg()
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-180), 7, "ac_jjzb_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, childNum=12})

    -- tv
    self.cfg=acJjzbVoApi:getResolveListCfgForShow()
    local tvY = 15
    local tvH = G_SH - tvY - 380

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, tvY)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    self:updateUI()
end


function acJjzbTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.cfg then
            return SizeOfTable(self.cfg)
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 135)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local info=self.cfg[idx+1]

        local cellH=130
        local backSprie = G_addScale9Sp(cell, ccp(G_SW/2, 130), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 130), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
        
        local iconSize = 90
        local fontSize = G_getLS(20,18)
    
        local costItem = FormatItem(info.r)[1]
        local hadNum = mechaVoApi:getStorePropList(costItem.key)

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rewardSp,scale=G_getItemIcon(costItem,iconSize,true,self.layerNum,checkTvScroll)
        rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
        rewardSp:setAnchorPoint(ccp(0.5,0.5))
        rewardSp:setPosition(ccp(65,cellH * 0.5))
        backSprie:addChild(rewardSp, 1)

        local numLabel=GetTTFLabel("x"..FormatNumber(hadNum),fontSize)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(G_getPx(rewardSp)+iconSize/2-5,G_getPy(rewardSp)-iconSize/2+5)
        backSprie:addChild(numLabel,1)
        numLabel:setScale(1/scale)


        local nameLb=G_addWrapLb(cell,ccp(140, G_getPy(rewardSp)+iconSize/2),costItem.name,fontSize, 300, {fColor = G_subTitleColor,anchorCcp=ccp(0, 1), lbType="left", childNum=3})

        local btnStr = getlocal("decompose")
        local function resolveFun()
            -- if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if true then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local resolveNum = 0
                local function requestBackFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.jjzb then
                        acJjzbVoApi:updateData(sData.data.jjzb)

                        if sData.data.reward then
                            FormatItem2(sData.data.reward,true,true)
                        end
                        if self.costGem then
                            playerVoApi:setGems(playerVoApi:getGems()-self.costGem)
                            self.costGem = nil
                        end
                        -- self:updateUI()
                        if self.parent and self.parent.update then
                            self.parent:update()
                        end
                    end
                end
                local function sureFun(rNum)
                    local cost = nil
                    local itemCost = nil
                    local num = acJjzbVoApi:getResolveTimesById(info.index)
                    if num >= info.count then -- 免费次数用完了
                        cost = info.cost * rNum
                    elseif rNum <= (info.count-num) then
                    else
                        local freeTime = math.max(0, info.count-num)
                        cost = info.cost * (rNum - freeTime)
                    end
                    itemCost = costItem.num * rNum
                    resolveNum = rNum
                    if itemCost and hadNum < itemCost then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                        return
                    elseif cost and cost > playerVoApi:getGems() then
                        local function buyGems()
                            if G_checkClickEnable()==false then
                                do return end
                            end
                            self.parent:close()
                            vipVoApi:showRechargeDialog(self.layerNum+1)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                        do return end
                    end
                    self.costGem = cost
                    local aid = nil
                    if cost then
                        local function sureFun1()
                            socketHelper:jjzb_resolve(info.index,rNum,cost,requestBackFun)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun1,getlocal("dialog_title_prompt"),getlocal("activity_xpdh_hint",{cost}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    else
                        socketHelper:jjzb_resolve(info.index,rNum,cost,requestBackFun)
                    end
                end

                local num = acJjzbVoApi:getResolveTimesById(info.index)
                local item = FormatItem(acJjzbVoApi:getAcCfg("specialProp"))[1]
                item.num = info.num
                local isCostGem = false
                local sliderMax=math.min(math.floor(hadNum/costItem.num),info.count - num)
                if num >= info.count then
                    isCostGem = true
                    sliderMax=math.min(math.floor(hadNum/costItem.num), acJjzbVoApi:getGemMaxNum())
                end

                local sliderMin = 1
                require("luascript/script/game/scene/gamedialog/activityAndNote/acJjzbExchangeSD")
                local td = acJjzbExchangeSD:new(item,sureFun,sliderMax,costItem,sliderMin,info,isCostGem)
                local params = {layerNum = self.layerNum+2, titleStr = getlocal("decompose"), width = 560, height = 525}
                td:init(params)
            end
        end
        local resolveItemPic1 = "newUI_btn6.png"
        local num = acJjzbVoApi:getResolveTimesById(info.index)
        if num >= info.count then--无分解次数
            resolveItemPic1 = "newUI_btn4.png"
        end
        local resolveItem, resolveMenu = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-95, G_getH(backSprie)/2-12), btnStr, resolveItemPic1, resolveItemPic1, resolveFun, {anchorCcp=ccp(0.5,0.5), touchNum=3})


        if info.count and info.count > 0 then
            local num = acJjzbVoApi:getResolveTimesById(info.index)
            local timesStr = getlocal("ac_xpdh_resolveTimes",{math.max(0, info.count-num),info.count})
            local timesLb=GetTTFLabelWrap(timesStr,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            timesLb:setAnchorPoint(ccp(0.5,0))
            timesLb:setPosition(resolveMenu:getPositionX(),resolveMenu:getPositionY()+resolveItem:getContentSize().height * 0.5 + 10)
            backSprie:addChild(timesLb)

            if num >= info.count then--无分解次数
                timesLb:setColor(G_ColorRed)
            end
        end

        if hadNum < costItem.num then--无可分解道具
            resolveItem:setEnabled(false)
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acJjzbTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self.tv then
            self.cfg=acJjzbVoApi:getResolveListCfgForShow()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acJjzbTab1:tick()
    
end