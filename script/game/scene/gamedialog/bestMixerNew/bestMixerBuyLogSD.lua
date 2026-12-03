-- 跨服军演 兑换记录小面板  所有团员的购买记录展示(非个人)
bestMixerBuyLogSD=newSmallDialog:new()

function bestMixerBuyLogSD:new()
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mixerBugLog = nil
    
    return nc
end

-- 同步其它参数 重写此方法就行
function bestMixerBuyLogSD:initOtherParams(params)
    if params then
        if params.mixerLog then
            self.mixerBugLog = params.mixerLog
        end
    end
end

-- 初始化内容，继承之后重写这个方法就行
function bestMixerBuyLogSD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local cellNum = #self.mixerBugLog
    local cellWidth = bgWidth-12
    local cellHeight = 94

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(bgWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx+1
            local cellData = self.mixerBugLog[cellIdx]
            if cellData then

                local time = cellData[1]
                local reward = FormatItem(cellData[6])[1]

                local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
                cellBg:setContentSize(CCSizeMake(cellWidth,cellHeight-4))
                cellBg:setAnchorPoint(ccp(0.5,0.5))
                cellBg:setPosition(bgWidth/2,cellHeight/2)
                cell:addChild(cellBg)

                local params = {}
                params.posX = 20
                params.headWidth = 60
                params.posY = cellHeight/2+params.headWidth/2
                params.parent = cellBg
                params.pic = cellData[3]
                params.border = cellData[4]
                params.add = cellData[5]
                G_addPhotoCommon(params)

                local nameLb = GetTTFLabelWrap(cellData[2],G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(params.posX+params.headWidth+20,params.posY+5)
                nameLb:setColor(G_subTitleColor)
                cellBg:addChild(nameLb)

                local descLb = GetTTFLabelWrap(getlocal("newBestMixer_logDesc",{reward.name}),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                descLb:setAnchorPoint(ccp(0,0))
                descLb:setPosition(nameLb:getPositionX(),params.posY-params.headWidth-5)
                cellBg:addChild(descLb)

                local timeLb = GetTTFLabelWrap(G_getDateStr(time,true,true),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                timeLb:setAnchorPoint(ccp(1,0.5))
                timeLb:setPosition(cellWidth-20,cellHeight/2)
                cellBg:addChild(timeLb)

            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,bgHeight-30),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tableView:setPosition(0,20)
    tableView:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(tableView,1)

    if cellNum <= 0 then
        local nodataLb = GetTTFLabelWrap(getlocal("platWar_noRecord"),G_t4,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nodataLb:setAnchorPoint(ccp(0.5,0.5))
        nodataLb:setPosition(bgWidth/2,bgHeight/2)
        nodataLb:setColor(G_ColorWhite)
        self.contentBg:addChild(nodataLb)
    end
end
