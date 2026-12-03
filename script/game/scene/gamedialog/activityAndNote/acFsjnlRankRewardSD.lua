
-- 活动仿生聚能炉 排行奖励预览
acFsjnlRankRewardSD=newSmallDialog:new()

function acFsjnlRankRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJtzdy/acJtzdyImage")
    return nc
end

function acFsjnlRankRewardSD:dispose()
    G_rp("public/acJtzdy/acJtzdyImage")
end

function acFsjnlRankRewardSD:initOtherParams(params)
    
end

function acFsjnlRankRewardSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 5}
end

function acFsjnlRankRewardSD:initLayer(layer)
    local cellHeight = 172
    local dataList = acFsjnlVoApi:getCfg("ranking")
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

                local rankStr = cellData.range[1] == cellData.range[2] and getlocal("ac_zlcb_pmjl1",cellData.range) or getlocal("ac_zlcb_pmjl2",cellData.range)
                local subTitleLb=GetTTFLabelWrap(rankStr,G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                subTitleLb:setPosition(G_getW(titleBg)/2,G_getH(titleBg)/2)
                titleBg:addChild(subTitleLb,1)

                local rwdTb = FormatItem(cellData.r,nil,true)
                local posXTb = G_getIconSequencePosx(2,120,G_getW(bkg)/2,#rwdTb)
                local posY = 65
                for k, v in pairs(rwdTb) do
                    local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
                    local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],posY), 100, v, {showFdj=showFangDaJing, touchNum=touchPriority, callFun=checkTvScroll, anchorCcp=ccp(0.5,0.5), isShowNum=true})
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


