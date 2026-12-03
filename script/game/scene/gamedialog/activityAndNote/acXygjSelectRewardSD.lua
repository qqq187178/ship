-- 海域争霸技能界面
acXygjSelectRewardSD=newSmallDialog:new()

function acXygjSelectRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdxTb = {}
    nc.skillIconTb = {}

    return nc
end

function acXygjSelectRewardSD:disposeOther()

end

function acXygjSelectRewardSD:initOtherParams(params)
    if params then
        if params.xygjSelectCallBack then
            self.xygjSelectCallBack = params.xygjSelectCallBack
        end
    end
end

function acXygjSelectRewardSD:initContent()

    local tvBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    tvBgSp:setContentSize(CCSize(self.conW,self.conH-100))
    tvBgSp:setAnchorPoint(ccp(0.5, 1))
    tvBgSp:setPosition(self.conW / 2, self.conH)
    self.contentBg:addChild(tvBgSp)

    local listTv
    local cellWidth = G_getW(tvBgSp)
    local rowNum = 4
    local iconWidth = 100
    local cellHeight = 170
    local posXTb = G_getIconSequencePosx(1,(cellWidth-30)/rowNum,30,rowNum)
    local rewardList = acXygjVoApi:getBigRewardByIdx()
    local cellNum = math.ceil(SizeOfTable(rewardList)/rowNum)
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickCheck(p1,p2,tag)
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                print("tag === ",tag)
                local index = tag - 100
                local num, maxNum, selectIdxList = self:getCurSelectNum()
                if self.selectIdxTb[index] ~= true and num >= maxNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_selectRewardPrompt2"),28)
                    do return end
                end
                if self.skillIconTb[index] and tolua.isnull(self.skillIconTb[index]) == false then
                    if self.selectIdxTb[index] == true then
                        self.selectIdxTb[index] = nil 
                    else
                        self.selectIdxTb[index] = true
                    end
                    self.skillIconTb[index]:setVisible(self.selectIdxTb[index] == true and true or false)
                end
                self:refreshSelectNum()
            end

            for k = 1, rowNum, 1 do
                local index = idx * rowNum + k
                local cellData = rewardList[index]
                if cellData then
                    local itemIconSp,itemIconScale = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight-55), iconWidth, cellData, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
                    G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select2.png", {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, tag=(100+index), callFun=clickCheck})
                    local checkSp = G_addSp(cell, ccp(G_getPx(itemIconSp)+iconWidth/2,30), "newUI_select1.png", {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
                    local isSelected = acXygjVoApi:checkSelectRewardFlag(index)
                    checkSp:setVisible(isSelected)
                    if isSelected then
                        self.selectIdxTb[index] = true
                    end
                    self.skillIconTb[index] = checkSp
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,G_getH(tvBgSp)-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)

    local function clickOkHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local num, maxNum, selectIdxList = self:getCurSelectNum()
        if num < maxNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_selectRewardPrompt1",{maxNum}),28)
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acXygjVoApi:updateSpecialData(sData.data.xygj)
                if self.xygjSelectCallBack then
                    self.xygjSelectCallBack()
                end
                self:close()
            end
        end
        socketHelper:xygj_selectRwd(requestCallBack,selectIdxList)
    end

    local okItem,okMenu = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,40), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn5.png", "newUI_btn5.png", clickOkHandler, {fsize=G_getLS(20,16), anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6})

    self.selectNumLb=G_addLb(self.contentBg, ccp(self.conW/2, 80), "", G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorWhite})

    self:refreshSelectNum()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {tvBgSp:getPositionY(), tvBgSp:getPositionY()-tvBgSp:getContentSize().height}, 5}
end

function acXygjSelectRewardSD:getCurSelectNum()
    local num = 0
    local selectIdx = {}
    for k,v in pairs(self.selectIdxTb) do
        if v == true then
            num = num + 1
            table.insert(selectIdx, k)
        end
    end
    return num, acXygjVoApi:getCfg("chooseNums"), selectIdx
end

function acXygjSelectRewardSD:refreshSelectNum()
    if self.selectNumLb then
        local num, maxNum = self:getCurSelectNum()
        if self:checkCanRefresh() == false then
            do return end
        end
        self.selectNumLb:setString(getlocal("acXygj_selectRewardNum",{num,maxNum}))
    end
end



