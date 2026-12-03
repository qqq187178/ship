-- 表白屋第二个页签
acBbwTab2=commonDialog:new()

function acBbwTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acBbwTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBbwTab2:initTableView()
    self:initBanner()
    self.tvH = G_SH - 250 - 10
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 1)
    
end

function acBbwTab2:initBanner()
    local sy=G_SH-150
    local bkgStr = "public/acBbw/acBbw_banner.jpg"
	local bannerBkg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=1})
    local bannerW = G_getW(bannerBkg)
    local bannerH = G_getH(bannerBkg)
    local fontSize = G_getLS(20, 18)
    -- 活动时间
    local timeStr1 = acBbwVoApi:getRewardTimeStr()
    local timeLabel1 = G_addWrapLb(bannerBkg, ccp(bannerW/2, bannerH - 15), getlocal("recRewardTime").." : "..timeStr1, fontSize, bannerW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    -- i
    local vo = acBbwVoApi:getAcVo()
    local keyI = "ac_bbw_info"
    if vo.version == 4 then
        keyI = "ac_bbw4_info"
    end
    G_addInfoBtn(bannerBkg, self.layerNum, ccp(bannerW - 25, bannerH - 25),  4, keyI, {touchNum=8, anchorCcp=ccp(1, 0.5), paramTb={{},{},{},acBbwVoApi:getSectionNumCfg()}})

    -- 活动描述
    G_addWrapLb(bannerBkg, ccp(bannerW/2, bannerH - 55), getlocal("ac_bbw_rewardTip"), fontSize, bannerW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

function acBbwTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return acBbwVoApi:getGiftCfgSize()
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, 120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rankIndex = idx+1
        local len = acBbwVoApi:getGiftCfgSize()
        local rewardTb = acBbwVoApi:getGiftCfgByIndex(rankIndex)--奖励配置
        local peopleTb = acBbwVoApi:getGiftPeopleTb(rankIndex)--获得该档奖励的
        local num = 0
        local cellH = 120
        if peopleTb then
            num = SizeOfTable(peopleTb)
        end

        local bgStr = "ac_bbw_rank_bkg4.png"
        if idx < 4 then
            bgStr = "ac_bbw_rank_bkg"..idx..".png"
        end
        local cellBg = G_addSp(cell, ccp(G_SW/2, cellH), bgStr, {anchorCcp=ccp(0.5, 1), childNum=1})
        if idx == 0 then
            G_addSp(cellBg, ccp(50, G_getH(cellBg)/2), "ac_bbw_rank_bkg_decoration.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        elseif idx > 0 and idx < 4 then
            G_addSp(cellBg, ccp(50, G_getH(cellBg)/2), "common_rank"..idx.."Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        else
            local numBg = G_addSp(cellBg, ccp(50, G_getH(cellBg)/2), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addLb(numBg, getCenterPoint(numBg), idx, 20, {anchorCcp=ccp(0.5,0.5)})
        end

        local rankStr = ""
        if rankIndex < len then
            if num > 0 then
                rankStr = getlocal("ac_bbw_rankNum",{num})
            else
                rankStr = getlocal("email_zanwu")
            end
        end
        local titleStr = getlocal("ac_bbw_rank"..rankIndex)
        local titleLabel = GetTTFLabelWrap(titleStr..": "..rankStr,G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLabel:setAnchorPoint(ccp(0, 0.5))
        titleLabel:setPosition(CCPointMake(110, G_getH(cellBg) - 15))
        cellBg:addChild(titleLabel)

        local posY = G_getH(cellBg)/2
        local tvW = G_getW(cellBg) - 100 - 160
        if rankIndex == len then
            tvW = G_getW(cellBg) - 100 - 20
        end
        local function callBack2(handler,fn,idx,cell)
            return self:eventHandler22(handler,fn,idx,cell,rewardTb,rankIndex)
        end
        local hd2= LuaEventHandler:createHandler(callBack2)
        local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(tvW,70),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
        tv:setAnchorPoint(ccp(0,0))
        tv:setPosition(ccp(95,0))
        cellBg:addChild(tv)
        self["tv"..rankIndex] = tv

        if rankIndex < len then
            --屏幕
            local luckBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
            luckBg:setContentSize(CCSizeMake(200,cellBg:getContentSize().height))
            luckBg:setAnchorPoint(ccp(0,0))
            luckBg:setPosition(ccp(cellBg:getContentSize().width-160,0))
            luckBg:setOpacity(0)
            luckBg:setTouchPriority(-(self.layerNum-1)*20-4)
            cellBg:addChild(luckBg)

            local function viewLuck()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if num > 0 then
                    acBbwVoApi:showLuckerListSD(self, self.layerNum, titleStr, peopleTb)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_rank_no_player"),30)
                end
            end
            local luckItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",viewLuck,nil,getlocal("ac_bbw_lucker"),G_getLS(20,16),11)
            luckItem:setAnchorPoint(ccp(1,0.5))
            local luckBtn=CCMenu:createWithItem(luckItem)
            luckBtn:setPosition(ccp(cellBg:getContentSize().width -10 ,posY))
            luckBtn:setTouchPriority(-(self.layerNum-1)*20-5)
            cellBg:addChild(luckBtn)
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

function acBbwTab2:eventHandler22(handler,fn,idx,cel,curRewardList,index)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(68, 70)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function checkTvScroll()
                if self["tv"..index] and self["tv"..index]:getScrollEnable()==true and self["tv"..index]:getIsScrolled()==false then
                    return true
                end
                return false
            end
            local iconSp, iconScale = G_getItemIcon(rewardItem,65,true,self.layerNum,checkTvScroll)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(0, 5))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-4)

            local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),18)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(G_getW(iconSp) - 5, 5)
            numLb:setScale(1/iconScale)
            iconSp:addChild(numLb)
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

function acBbwTab2:tick()

end

function acBbwTab2:updateUI()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acBbwTab2:dispose()
    G_rj("public/acBbw/acBbw_banner.jpg")
    self.layerNum = nil
    self.tv = nil
    self.tv2 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end