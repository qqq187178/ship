-- 军团研发 排名奖励预览
acJtyfRankRwdSD=newSmallDialog:new()

function acJtyfRankRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJtyfRankRwdSD:dispose()
end

function acJtyfRankRwdSD:initOtherParams(params)
end

function acJtyfRankRwdSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acJtyfRankRwdSD:initLayer(layer)

    local dataList = acJtyfVoApi:getCfg("rankList")
    local cellNum = #dataList
    self.cellHeight = {}
    local rowNum = 6
    local rowHeight = 80
    local function getCellHeight(index)
        local bRet = 28 + 10
        local cellData = dataList[index]
        if cellData then
            if cellData.rr then
                bRet = bRet + 28 + 10
                local tmp = FormatItem(cellData.rr, nil, true)
                bRet = bRet + math.ceil(#tmp / rowNum) * rowHeight
                bRet = bRet + 10
            end
            if cellData.mr then
                bRet = bRet + 28 + 10
                local tmp = FormatItem(cellData.mr, nil, true)
                bRet = bRet + math.ceil(#tmp / rowNum) * rowHeight
                bRet = bRet + 10
            end
        end
        return bRet
    end

    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            if self.cellHeight[idx+1] == nil then
                self.cellHeight[idx+1] = getCellHeight(idx+1)
            end
            return CCSizeMake(self.conW, self.cellHeight[idx+1])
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

            local cellHeight = self.cellHeight[idx+1]
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW-16,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})

                local titlePic = 4
                local rankStr = nil
                if cellData.i[1] == cellData.i[2] then
                    rankStr = getlocal("ac_zlcb_pmjl1",{cellData.i[1]})
                    titlePic = cellData.i[1]
                else
                    rankStr = getlocal("ac_zlcb_pmjl2",{cellData.i[1],cellData.i[2]})
                end

                local titleBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)), "acJtyf_rankTitle"..titlePic..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

                G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)/2), rankStr, G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local posY = G_getPy(titleBgSp) - G_getH(titleBgSp) - 10
                for i = 1, 2, 1 do
                    
                    local subTitleBgSp = G_addSp(bgSp, ccp(10, posY), "acJtyf_rwdTitle"..i..".png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                    G_addWrapLb(subTitleBgSp, ccp(10,G_getH(subTitleBgSp)/2), getlocal("ac_jtyf_rankRwd"..i), G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                    local rwdCfg = i == 1 and cellData.rr or cellData.mr
                    local rwdTb = FormatItem(rwdCfg, nil, true)
                    local rwdNum = #rwdTb
                    local posXTb = G_getIconSequencePosx(1, 80, 20, rowNum)
                    local iconPosY = posY - G_getH(subTitleBgSp) - 10
                    for k, v in pairs(rwdTb) do
                        local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%rowNum+1],iconPosY-math.floor((k-1)/rowNum)*80), 70, v, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true,showFdj=true})
                    end

                    posY = iconPosY - math.ceil(#rwdTb / rowNum) * rowHeight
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
    listTv:setPosition(0,10)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


