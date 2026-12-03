
-- 元宵城堡 宝箱奖励
acYxcbBoxRewardSD=newSmallDialog:new()

function acYxcbBoxRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acYxcbBoxRewardSD:dispose()

end

function acYxcbBoxRewardSD:initOtherParams(params)
end

function acYxcbBoxRewardSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acYxcbBoxRewardSD:initLayer(layer)
    
    local dataList = acYxcbVoApi:getBoxRewardList()
    local cellNum = SizeOfTable(dataList)
    local cellHeight = 110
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

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then

                local function clickHandler()
                    if checkTvScroll() == false then
                        do return end
                    end
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if cellData.status ~= 2 then
                        do return end
                    end

                    local function rCallBack()
                        if self:checkLayerValid() == true and listTv then
                            dataList = acYxcbVoApi:getBoxRewardList()
                            cellNum = SizeOfTable(dataList)
                            listTv:reloadData()
                        end
                    end
                    acYxcbVoApi:requestBoxRwd(rCallBack)
                end

                local bgPic = "acYxcb_rwdBg"..(cellData.status== 1 and 1 or 2)
                if cellData.status ~= 1 then
                    bgPic = bgPic .. "_v" .. acYxcbVoApi:getVersion()
                end
                local bgSp = G_addSp(cell, ccp(self.conW/2,cellHeight/2), bgPic..".png", {noTouch=cellData.status==1, layerNum=self.layerNum, touchNum=4, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1, isGray=cellData.status==0})

                G_addLb(bgSp, ccp(56,G_getH(bgSp)/2), cellData.lv, 22, {anchorCcp=ccp(0.5,0.5), childNum=1})
                
                if cellData.r then
                    local rwdTb = FormatItem(cellData.r, nil, true)
                    local rwdNum = #rwdTb
                    local iconW = 70
                    local posXTb = G_getIconSequencePosx(1, iconW+10, 110, 5)
                    for k, v in pairs(rwdTb) do
                        G_addItem(bgSp, self.layerNum, ccp(posXTb[k],G_getH(bgSp)/2), iconW, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                    end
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
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("platWar_noRecord"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end


