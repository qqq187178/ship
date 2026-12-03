
-- 军团总动员 奖励预览
acJtzdyRankRewardSD=newSmallDialog:new()

function acJtzdyRankRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabIdx = 1

    return nc
end

function acJtzdyRankRewardSD:dispose()

end

function acJtzdyRankRewardSD:initOtherParams(params)
    if params.rankType then
        self.rankType = params.rankType
    end
end

function acJtzdyRankRewardSD:initContent()
    self:initTabBtn()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 5}
end

function acJtzdyRankRewardSD:initTabBtn()

    if self.rankType == 1 then

        local tvLayerTb = {}
        local tabNum = 2
        self.tvH = self.conH - 100

        local function initHandler(k)
            if tvLayerTb[k] == nil then
                local layer = CCLayer:create()
                layer:setContentSize(CCSizeMake(self.conW,self.tvH))
                layer:setAnchorPoint(ccp(0,0))
                layer:setPosition(-9999,5)
                layer:setVisible(false)
                self.contentBg:addChild(layer)
                tvLayerTb[k] = layer
                self:initLayer(layer,k)
            end
        end

        local smallTabTb = {}
        local function onClickTab(tag)
            PlayEffect(audioCfg.mouseClick)
            local tabIdx = tag-10
            for k,v in pairs(smallTabTb) do
                if v:getTag()==(tabIdx+10) then
                    v:setEnabled(false)
                    self.tabIdx=tabIdx
                    v.fontLb:setColor(G_ColorWhite)
                else
                    v:setEnabled(true)
                    v.fontLb:setColor(G_ColorGray2)
                end
            end
            initHandler(tabIdx)
            for k,v in pairs(tvLayerTb) do
                if k==tabIdx then
                    v:setPositionX(0)
                    v:setVisible(true)
                else
                    v:setPositionX(-99999)
                    v:setVisible(false)
                end
            end
        end

        local pic1,pic2="newUI_tab_gold_1.png","newUI_tab_gold_2.png"
        local posXTb = G_getIconSequencePosx(2,(self.conW-20)/tabNum,self.conW/2,tabNum)
        local tabArray = CCArray:create()
        for k = 1, tabNum, 1 do
            local tabItem = CCMenuItemImage:create(pic1, pic2, pic2)
            tabItem:registerScriptTapHandler(onClickTab)
            tabItem:setPosition(posXTb[k],self.conH-30)
            tabItem:setTag(k+10)
            tabItem:setEnabled(k~=self.tabIdx)
            tabArray:addObject(tabItem)

            local fontLb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("ac_jtzdy_rankTab"..(k)), G_getLS(22,18), 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
            tabItem.fontLb = fontLb

            smallTabTb[k] = tabItem
        end
        local tabMenu = CCMenu:createWithArray(tabArray)
        tabMenu:setPosition(ccp(0,0))
        tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(tabMenu,1)

        onClickTab(self.tabIdx + 10)
    else
        self.tvH = self.conH - 10
        self:initLayer(self.contentBg)
    end
end

function acJtzdyRankRewardSD:initLayer(layer, tab)
    if tab then
        G_addWrapLb(layer, ccp(G_getW(layer)/2, self.tvH+20), getlocal("ac_jtzdy_rankRwdTopDesc",{acJtzdyVoApi:getCfg("pRankGroupLimit")[tab]}), G_getLS(20,16), self.conW-20, {fColor=G_weakWarningColor,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=10})
    end
    local cellWidth = self.conW
    local cellHeight = 175
    local dataList = acJtzdyVoApi:getRankRewardCfg(self.rankType)
    if tab then
        dataList = dataList[tab]
    end
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local index = idx + 1
            local cellData = dataList[index]
            if cellData then
                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 2, 2),function()end)
                bkg:setContentSize(CCSizeMake(self.conW-15, cellHeight-6))
                bkg:setPosition(self.conW/2, cellHeight/2)
                cell:addChild(bkg)
                local titleBg = G_addSp(bkg, ccp(G_getW(bkg)/2,G_getH(bkg)), index<4 and "acJtzdy_rankRwdBg"..index..".png" or "newUI_titleBkg3.png", {noTouch=true,anchorCcp=ccp(0.5,1)})

                local rankStr = cellData.rank[1] == cellData.rank[2] and getlocal("ac_zlcb_pmjl1",cellData.rank) or getlocal("ac_zlcb_pmjl2",cellData.rank)
                local subTitleLb=GetTTFLabelWrap(rankStr,G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                subTitleLb:setPosition(G_getW(titleBg)/2,G_getH(titleBg)/2)
                titleBg:addChild(subTitleLb,1)

                local rwdTb = FormatItem(cellData.r,nil,true)
                local posXTb = G_getIconSequencePosx(2,120,G_getW(bkg)/2,#rwdTb)
                local posY = 65
                for k, v in pairs(rwdTb) do
                    local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],posY), 100, v, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.tvH),nil)
    listTv:setPosition(0,0)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


