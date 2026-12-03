
-- 花花僵尸 排名奖励展示小界面
acHhjsRankRewardSD=newSmallDialog:new()

function acHhjsRankRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/aczjdz_new")
    return nc
end

function acHhjsRankRewardSD:dispose( ... )
    G_rp("public/aczjdz_new")
end

function acHhjsRankRewardSD:initOtherParams(params)
    self.rankType = params.rankType or 1
end

function acHhjsRankRewardSD:initContent()

    local startPosY = self.dialogHeight-60

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(self.dialogWidth-10,startPosY-20))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,startPosY)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 130
    local dataList = acHhjsVoApi:getNewRankRewardCfg(self.rankType)
    local cellNum = SizeOfTable(dataList)
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local cellData = dataList[index]
            if cellData then
                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
                bkg:setContentSize(CCSizeMake(bgWidth-15, cellHeight-6))
                bkg:setPosition(bgWidth/2, cellHeight/2)
                cell:addChild(bkg)
                G_addSp(bkg, ccp(3,G_getH(bkg)-2), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})

                local rankStr = cellData.num[1] == cellData.num[2] and getlocal("ac_zlcb_pmjl1",cellData.num) or getlocal("ac_zlcb_pmjl2",cellData.num)
                local subTitleLb=GetTTFLabelWrap(rankStr,G_getLS(22,18),CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                subTitleLb:setPosition(20,bkg:getContentSize().height-18)
                subTitleLb:setAnchorPoint(ccp(0,0.5))
                bkg:addChild(subTitleLb,1)

                local rwdTb = FormatItem(cellData.reward,nil,true)
                local posXTb = G_getIconSequencePosx(1,75,subTitleLb:getPositionX(),#rwdTb)
                local posY = 43
                for k, v in pairs(rwdTb) do
                    G_dayin(v)
                    local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],posY), 65, v, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                end
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,contentBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv)

end




