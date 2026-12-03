warTaleSubTaleSD=newSmallDialog:new()

function warTaleSubTaleSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/warTale/warTale2")

    return nc
end

function warTaleSubTaleSD:disposeOther()
    G_rp("public/warTale/warTale2")
    G_rj("public/warTale/warTale_sdBg_L.png")
end

function warTaleSubTaleSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_L.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1})
    self.bgSp = bgSp
    self.bgH = G_getH(bgSp)
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, self.bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=9})
    -- 标题
    self.titleLb:setVisible(false)

    -- 防止点穿
    G_addScale9Sp(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(bgSp), 125), {opacity=0,anchorCcp=ccp(0.5,1),childNum=2,callFun=function ()end,layerNum=self.layerNum,touchNum=9})
    G_addScale9Sp(bgSp, ccp(G_getW(bgSp)/2,0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(bgSp), 280), {opacity=0,anchorCcp=ccp(0.5,0),childNum=2,callFun=function ()end,layerNum=self.layerNum,touchNum=9})

    -- 筛选
    local filterY = 260
    local function showFilter()
        local function closeCallBack(param)
            self.filterTb = {}
            for k, v in pairs(param) do
                if v == 1 then
                    table.insert(self.filterTb,k)
                end
            end
            if #self.filterTb > 0 then
                self.filterFlag = true
            else
                self.filterFlag = false
            end
            self:showPage()
        end
        warTaleVoApi:showFilterDialog(self.layerNum+1,self.dataTb.taleType,closeCallBack)
    end
    local filterSp = G_addSp(self.bgSp, ccp(410,filterY), "warTale_filterBtn.png", {anchorCcp=ccp(0,0.5)})
    G_addScale9Sp(filterSp, ccp(0, G_getH(filterSp)/2), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(80, 30), {opacity=0,anchorCcp=ccp(0,0.5),childNum=2,callFun=showFilter,layerNum=self.layerNum,touchNum=9})
    G_addLb(self.bgSp, ccp(filterSp:getPositionX()+G_getW(filterSp)+5,filterY), getlocal("warTale_lb11"), G_getLS(20, 18), {childNum=3,anchorCcp = ccp(0, 0.5)})

    self.allClearLb = G_addLb(self.bgSp, ccp(self.bgW/2, self.bgH/2), getlocal("warTale_lb23"), G_getLS(20, 18), {childNum=8,anchorCcp = ccp(0.5, 0.5), fColor = ccc3(56,28,18)})

    self.filterFlag=false
    self:showPage()
    self:showSkillAndReward()
end

function warTaleSubTaleSD:showPage() 
    if self ~= nil and self.pageNode ~= nil then
		self.pageNode:removeFromParentAndCleanup(true)
		self.pageNode = nil
	end

    self.tvTb={}
	self.pageNode = CCNode:create()
	self.pageNode:setPosition(0,0)
	self.bgSp:addChild(self.pageNode,3)

    self.list={}
    self.pageTb={}
    self.tvCellNum={}
    self.tvSNum = 30
    self.tvCellH = 140

    self.quaNum=warTaleVoApi:getQuaNum()
    local pageN=self.filterFlag == true and (self.quaNum+1) or self.quaNum
    self.page = self.filterFlag == true and pageN or 1
    self.pageN = pageN
    self.dotTb = {}
    self.dotGTb = {}
    for i=1,pageN do
        local backSprie=self:initPageDetail(i)
        self.list[i]=backSprie
        if self.page==i then
            self.tvCellNum[i] = self.tvSNum
            self:initPageDetailTv(i)
        end
        local picName = "warTale_sdTab"..i..".png"
        if i == pageN and self.filterFlag == true then
            picName = "warTale_sdTab0.png"
        end
        self.dotTb[i] = G_addSp(self.pageNode, ccp(self.bgW/2-(14*pageN+13*(pageN-1))/2+(i-1)*(13+14)+10, 260), picName, {anchorCcp=ccp(0.5,0.5),childNum=2})
        self.dotGTb[i] = G_addOneEff(self.dotTb[i], ccp(G_getW(self.dotTb[i])/2-2,G_getH(self.dotTb[i])/2+3), 15, "warTaleAni_dotG_", {startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.28,isOne=false})
        self.dotGTb[i]:setVisible(false)
    end

    self.dotTb[self.page]:setScale(1.6)
    self.dotGTb[self.page]:setVisible(true)
    self.curPage = self.page
    require "luascript/script/componet/pageDialog"
    self.filterPageDialog=pageDialog:new()
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self.page=topage
    end
    local posY=self.bgH/2
    local leftBtnPos=ccp(10,posY)
    local rightBtnPos=ccp(self.bgW-10,posY)
    local function movedCallback(turnType,isTouch)
        local canMove=true
        if self.page and self.tvTb then
            local turnPage=self.page+1
            if turnType==1 then
                turnPage=self.page-1
            end
            if turnPage<=0 then
                turnPage=pageN
            elseif turnPage>pageN then
                turnPage=1
            end
            if self.tvTb[turnPage] then
                if ((self.filterFlag == true) and (turnPage < self.pageN)) or (self.filterFlag == false) then
                    warTaleVoApi:refreshCarList(self.dataTb.taleType,turnPage)
                end
                self.tvCellNum[turnPage] = self.tvSNum
                self.pageTb[turnPage]=self:getCellData(turnPage)
                self.tvTb[turnPage]:stopAllActions()
                self.tvTb[turnPage]:reloadData()
            else
                if ((self.filterFlag == true) and (turnPage < self.pageN)) or (self.filterFlag == false) then
                    warTaleVoApi:refreshCarList(self.dataTb.taleType,turnPage)
                end
                self.tvCellNum[turnPage] = self.tvSNum
                self:initPageDetailTv(turnPage)
            end
            for k, v in pairs(self.dotTb) do
                if turnPage == k then
                    v:setScale(1.6)
                    self.dotGTb[k]:setVisible(true)
                else
                    v:setScale(1)
                    self.dotGTb[k]:setVisible(false)
                end
            end
            if #self.pageTb[turnPage] > 0 then
                self.allClearLb:setVisible(false)
            else
                self.allClearLb:setVisible(true)
            end
            -- 左右两侧指向箭头上的红点
            local lFlag, rFlag = self:getLRActiveFlag(turnPage)
            if self.lRedP then
                self.lRedP:setVisible(lFlag)
            end
            if self.rRedP then
                self.rRedP:setVisible(rFlag)
            end

            self.curPage = turnPage
            if self.tvTb[self.page] and isTouch==true then
                local tv=self.tvTb[self.page]
                if tv and tv.getScrollEnable and tv.getIsScrolled then
                    canMove=false
                    if tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                        canMove=true
                    end
                end
            end
        end
        return canMove
    end
    self.filterPageDialog:create("panelItemBg.png",CCSizeMake(self.bgW,self.bgH),CCRect(20, 20, 10, 10),self.pageNode,ccp(0,0),self.layerNum,self.page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,movedCallback,999,nil,"newUI_arrow_left.png",true,nil,nil,nil,5)
    self.filterPageDialog.leftBtn:setScale(2)
    self.filterPageDialog.rightBtn:setScale(2)

    -- 按钮上的红点
    self.lRedP = self.filterPageDialog.leftBtn:getChildByTag(444)
    self.lRedP:setScale(0.5)
    self.lRedP:setPositionX(G_getW(self.filterPageDialog.leftBtn)/2)
    self.rRedP = self.filterPageDialog.rightBtn:getChildByTag(444)
    self.rRedP:setScale(0.5)
    self.rRedP:setPositionX(G_getW(self.filterPageDialog.rightBtn)/2)

    local lFlag, rFlag = self:getLRActiveFlag(self.page)
    self.lRedP:setVisible(lFlag)
    self.rRedP:setVisible(rFlag)
end

function warTaleSubTaleSD:initPageDetail(indx)
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgW, self.bgH-280-120))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(0,self.bgH-120))
    self.pageNode:addChild(backSprie,2)
    backSprie:setOpacity(0)
    return backSprie
end

-- 判断某个翻页前后页是不是有可以激活的条目
function warTaleSubTaleSD:getLRActiveFlag(pIndex)
    local lFlag = false
    local rFlag = false

    local lIndex=pIndex-1
    local rIndex=pIndex+1
    if lIndex<=0 then
        lIndex=self.pageN
    end
    if rIndex>self.pageN then
        rIndex=1
    end

    if self.filterFlag == true and (lIndex > self.quaNum or rIndex > self.quaNum) then
        local hasFilterActiveItem = false
        local cardArr = self:getCellData(self.quaNum+1)
        if #cardArr > 0 then
            for k, v in pairs(cardArr) do
                if v and v.canUnlock == true then
                    hasFilterActiveItem = true
                    do break end
                end
            end
        end

        if lIndex > self.quaNum then
            lFlag = hasFilterActiveItem
        elseif rIndex > self.quaNum then
            rFlag = hasFilterActiveItem
        end
    else
        local cardListL = self:getCellData(lIndex)
        if #cardListL > 0 then
            for k, v in pairs(cardListL) do
                if v and v.canUnlock == true then
                    lFlag = true
                    do break end
                end
            end
        end

        local cardListR = self:getCellData(rIndex)
        if #cardListR > 0 then
            for k, v in pairs(cardListR) do
                if v and v.canUnlock == true then
                    rFlag = true
                    do break end
                end
            end
        end
    end

    return lFlag, rFlag
end


function warTaleSubTaleSD:getCellData(index)
    if ((self.filterFlag == true) and (index < self.pageN)) or (self.filterFlag == false) then
        return warTaleVoApi:getCarList(self.dataTb.taleType,index)
    else
        local result = {}
        local temp1 = {}
        local temp2 = {}
        local temp3 = {}
        local function fliter(attTb,skillK)
            local isShowUnlocked = false
            for k, v in pairs(self.filterTb) do
                if v == "showUnlocked" then
                    isShowUnlocked = true
                end
            end
            for k, v in pairs(self.filterTb) do
                if isShowUnlocked == true then
                    if attTb[v] ~= nil and attTb[v] > 0 then
                        return true
                    end
                else
                    if warTaleVoApi:getCarIsUnlocked(self.dataTb.taleType,skillK) == false then
                        if attTb[v] ~= nil and attTb[v] > 0 then
                            return true
                        end
                    end
                end
            end
            return false
        end
        for k, v in pairs(warTaleVoApi:getCfg().car[self.dataTb.taleType]) do
            if fliter(v.att,k) == true then
                if warTaleVoApi:getCarIsUnlocked(self.dataTb.taleType,k) == true then
                    v.index = k
                    v.needWN = false
                    v.canUnlock = false
                    table.insert(temp3,v)
                else
                    if warTaleVoApi:getCarCanUnlock(self.dataTb.taleType,k) == 1 then
                        v.index = k
                        v.needWN = false
                        v.canUnlock = true
                        table.insert(result,v)
                    elseif warTaleVoApi:getCarCanUnlock(self.dataTb.taleType,k) == 2 then
                        v.index = k
                        v.needWN = true
                        v.canUnlock = true
                        table.insert(temp1,v)
                    else
                        v.index = k
                        v.needWN = false
                        v.canUnlock = false
                        table.insert(temp2,v)
                    end
                end
            end
        end
        for k, v in pairs(temp1) do
            table.insert(result,v)
        end
        for k, v in pairs(temp2) do
            table.insert(result,v)
        end
        for k, v in pairs(temp3) do
            table.insert(result,v)
        end
        return result
    end
end
function warTaleSubTaleSD:initPageDetailTv(index)
    local backSprie=self.list[index]
    if backSprie then
        backSprie=tolua.cast(backSprie,"LuaCCScale9Sprite")
        local bgWidth=backSprie:getContentSize().width
        local bgHeight=backSprie:getContentSize().height
        local height=self.tvCellH
        self.pageTb[index]=self:getCellData(index)
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return self.tvCellNum[index]
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(bgWidth-20,height)
                return tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local function showCell()
                    local cellBgPicName = "warTale_sdCellBg"..index..".png"
                    if index > self.quaNum then
                        cellBgPicName = "warTale_sdCellBg0.png"
                    end
                    local skillCfg = self.pageTb[index][idx+1]
                    if #self.pageTb[index] > 0 then
                        self.allClearLb:setVisible(false)
                    else
                        self.allClearLb:setVisible(true)
                    end
                    if skillCfg then
                        local isGray = false
                        local btnActiveStr = "warTale_seal1.png"
                        local needWN = skillCfg.needWN
                        if skillCfg.canUnlock == false then
                            isGray = true
                            btnActiveStr = "warTale_seal0.png"
                        end
                        local needWNNum = 0
                        local cellBg = G_addSp(cell, ccp((bgWidth-20)/2,height/2), cellBgPicName, {anchorCcp=ccp(0.5,0.5),isgray=isGray})
                        local titleLb = G_addLb(cellBg, ccp(15,G_getH(cellBg)-12), getlocal("warTale_carName_"..skillCfg.qua), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5),fColor=ccc3(56,28,18)})
                        local iconSize = 60
                        for k, v in pairs(skillCfg.need) do
                            local item = FormatItem({me={{[v]=1,index=1}}})[1]
                            local itemIcon = G_getItemIcon(item, iconSize, true, self.layerNum)
                            itemIcon:setTouchPriority(-(self.layerNum-1)*20-5)
                            itemIcon:setAnchorPoint(ccp(0, 0))
                            itemIcon:setPosition(ccp(15+65*(k-1), 30))
                            cellBg:addChild(itemIcon, 1)

                            if warTaleVoApi:getCardsNum(v) == 0 then
                                local grayPic = G_addScale9Sp(cellBg, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(iconSize, iconSize), {anchorCcp=ccp(0,0),childNum=2,opacity=180})
                                if needWN == true and skillCfg.canUnlock == true then
                                    needWNNum = needWNNum + 1
                                    -- G_addRectFlicker2(grayPic,1.2,1.2,2,"y", flickerPos, lnum, true)
                                end
                            end
                        end

                        local starTbX = {}
                        for i = 1, skillCfg.tale, 1 do
                            local starPic = "warTale_skStar.png"
                            if isGray == true then
                                starPic = "warTale_skStar1.png"
                            end
                            local starSp = G_addSp(cellBg, ccp(G_getW(cellBg)-20-25*(i-1), titleLb:getPositionY()), starPic, {anchorCcp=ccp(0.5,0.5),scale=0.6})
                            starTbX[i] = starSp:getPositionX()
                        end
                        local function active()
                            local function socketCallback(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true then
                                    warTaleVoApi:updateData(sData.data)
                                    warTaleVoApi:removeCarList(self.dataTb.taleType,skillCfg.qua,idx+1)
                                    if self.sScoreLb and tolua.cast(self.sScoreLb, "CCLabelTTF") then
                                        self.sScoreLb:setString(getlocal("warTale_tScoreLb2",{warTaleVoApi:getSubScore(self.dataTb.taleType), getlocal("warTale_subName"..self.dataTb.taleType)}))
                                    end
                                    local function refresh()
                                        if ((self.filterFlag == true) and (index < self.pageN)) or (self.filterFlag == false) then
                                            warTaleVoApi:refreshCarList(self.dataTb.taleType,index)
                                        end
                                        -- self:showActiveAni(starTbX,self.tvTb[index]:getRecordPoint().y+(self.tvCellNum[index]-idx)*140-620,index) -- todo
                                        self.tvCellNum[index] = self.tvSNum
                                        self.pageTb[index]=self:getCellData(index)
                                        self.tvTb[index]:stopAllActions()
                                        self.tvTb[index]:reloadData()
                                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("buffSuccess"), 30)
                                        if self.boxGlow then
                                            local hasR = warTaleVoApi:checkHasSubTaleR(self.dataTb.taleType)
                                            self.boxGlow:setVisible(hasR == true)
                                        end
                                    end
                                    self.c0Lb:setString("x"..FormatNumber(warTaleVoApi:getC0Num()))
                                    -- local cDelay = CCDelayTime:create(0)
                                    -- local cCallFunc1 = CCCallFuncN:create(refresh)
                                    -- local cAcArr = CCArray:create()
                                    -- cAcArr:addObject(cDelay)
                                    -- cAcArr:addObject(cCallFunc1)
                                    -- local cSeq = CCSequence:create(cAcArr)
                                    -- self.bgLayer:runAction(cSeq)
                                    refresh()
                                end
                            end	
                            local function sureFunc()
                                if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 171) then
                                    otherGuideMgr:toNextStep()
                                end
                                if skillCfg.canUnlock == true then
                                    local isUse = nil
                                    if skillCfg.needWN == true then
                                        isUse = 1
                                    end
                                    socketHelper:warTaleUnlock(self.dataTb.taleType,skillCfg.index,isUse,socketCallback)
                                else
                                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb10"), 30)
                                end
                            end
                            if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 170) then
                                otherGuideMgr:toNextStep()
                            end
                            local hintStr = getlocal("warTale_lb13")
                            if needWNNum > 0 then
                                hintStr = getlocal("warTale_lb19",{needWNNum})
                            end
                            local function secondTipFunc(sbFlag)
                                local keyName="warTale_active"
                                local sValue=base.serverTime .. "_" .. sbFlag
                                G_changePopFlag(keyName,sValue)
                            end
                            local keyName="warTale_active"
                            if G_isPopBoard(keyName) then
                                -- G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), hintStr, true, sureFunc,secondTipFunc,nil,nil,nil,nil,nil,true)
                                G_showSecondConfirmNew(self.layerNum + 1,getlocal("dialog_title_prompt"),hintStr,true,sureFunc,secondTipFunc)
                            else
                                sureFunc()
                            end
                        end
                        local activeSp = G_addSp(cellBg, ccp(G_getW(cellBg)-50, 50), btnActiveStr, {childNum=3,anchorCcp=ccp(0.5,0.5),callFun=active,layerNum=self.layerNum,touchNum=5})
                        G_addLb(activeSp, getCenterPoint(activeSp), getlocal("activation"), G_getLS(18, 16), {childNum=1,anchorCcp = ccp(0.5, 0.5)})
                        local attLbText = ""
                        for k, v in pairs(skillCfg.att) do
                            attLbText = attLbText..getlocal("warTale_statLb_"..k,{G_keepAttributeValue(k, v, 2, true, false)}).."  "
                        end
                        G_addLb(cellBg, ccp(titleLb:getPositionX(), 15), attLbText, G_getLS(18, 16), {childNum=4, anchorCcp = ccp(0, 0.5), fColor = ccc3(56,28,18)})
                        if warTaleVoApi:getCarIsUnlocked(self.dataTb.taleType,skillCfg.index) == true then
                            G_addScale9Sp(cellBg, getCenterPoint(cellBg), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(cellBg), G_getH(cellBg)), {opacity=0,anchorCcp=ccp(0.5,0.5),childNum=2,callFun=function ()end,layerNum=self.layerNum,touchNum=6})
                            local getMark = G_addSp(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)/2), "warTale_getMark1.png", {childNum=99,anchorCcp=ccp(0.5,0.5)})                
                            G_addLb(getMark, ccp(G_getW(getMark)/2,G_getH(getMark)/2), getlocal("serverwarteam_activated"), G_getLS(20, 18), {childNum=1,anchorCcp = ccp(0.5, 0.5)})
                        end
                    end
                end

                -- if idx<=10 then
                --     showCell()
                -- else
                --     local dly=CCDelayTime:create(idx*0.05)
                --     local callFunc=CCCallFunc:create(showCell)
                --     local seq=CCSequence:createWithTwoActions(dly,callFunc)
                --     cell:runAction(seq)
                -- end
                showCell()

                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                if self.tvTb[index] and self.tvTb[index]:getRecordPoint().y > 30 then
                    local rcpoint = self.tvTb[index]:getRecordPoint()
                    --local maxShowNum = #self.pageTb[index]
                    local maxShowNum = math.min(#self.pageTb[index],50)
                    local insertCount = 0
                    for i = 1, 1, 1 do
                        if self.tvCellNum[index] < maxShowNum then
                            self.tvCellNum[index] = self.tvCellNum[index] + 1
                            self.tvTb[index]:insertCellAtIndex(self.tvCellNum[index]-1)
                            insertCount = insertCount + 1
                        end
                    end
                    if insertCount > 0 then
                        rcpoint.y = rcpoint.y - self.tvCellH * insertCount
                        self.tvTb[index]:recoverToRecordPoint(rcpoint)
                    end
                end
                isMoved=true
            elseif fn=="ccTouchEnded"  then
                if self.tvTb[index] and self.tvTb[index]:getRecordPoint().y > 30 then
                    local rcpoint = self.tvTb[index]:getRecordPoint()
                    local insertNum = 6
                    --local maxShowNum = #self.pageTb[index]
                    local maxShowNum = math.min(#self.pageTb[index],50)
                    local insertCount = 0
                    for i = 1, insertNum, 1 do
                        if self.tvCellNum[index] < maxShowNum then
                            self.tvCellNum[index] = self.tvCellNum[index] + 1
                            self.tvTb[index]:insertCellAtIndex(self.tvCellNum[index]-1)
                            insertCount = insertCount + 1
                        end
                    end
                    if insertCount > 0 then
                        rcpoint.y = rcpoint.y - self.tvCellH * insertCount
                        self.tvTb[index]:recoverToRecordPoint(rcpoint)
                    end
                end
            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth-20,bgHeight-10),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
        tv:setPosition(ccp(10,5))
        backSprie:addChild(tv,2)
        tv:setMaxDisToBottomOrTop(80)
        self.tvTb[index]=tv
    end
end

function warTaleSubTaleSD:showActiveAni(starTbX,tvPosY) 
    local glowDelay = {0,0.03,0.06,0.09,0.12,0.15}
    local baseTime = math.sqrt((starTbX[1]-347)^2+(tvPosY+35)^2)/900
    local flyDelay = {1,1.3,1.6,1.9,2.2,2.5}
    local targetX,targetY = self.starSp:getPosition()
    local targetPos = ccp(targetX+16,targetY)
    for k, v in pairs(starTbX) do
        local basePic = G_addSp(self.bgSp, ccp(v+58,tvPosY+900), "warTale_skStar.png", {childNum=9,anchorCcp=ccp(0.5,0.5)})
        local starG = G_addOneEff(basePic, getCenterPoint(basePic), 29, "warTale_starG_", {delay=1/30,startIdx=10,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})

        local delay = CCDelayTime:create(glowDelay[k])
        local fade1 = CCFadeTo:create(0, 0)
        local fade2 = CCFadeTo:create(5/30, 255)
        local fade3 = CCFadeTo:create(5/30, 0)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fade1)
        acArr:addObject(fade2)
        acArr:addObject(fade3)
        local seq = CCSequence:create(acArr)
        starG:runAction(seq)

        local function clear()
            basePic:removeFromParentAndCleanup(true)
        end
        local function playAni()
            G_addOneEff(basePic, getCenterPoint(basePic), 29, "warTale_starG_", {delay=1/30,startIdx=10,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,isOne=true})
        end
        local cDelay = CCDelayTime:create(glowDelay[k])
        local cMoveTo = CCMoveTo:create(flyDelay[k]*baseTime, targetPos)
        local cCallFunc1 = CCCallFuncN:create(playAni)
        local cDelay1 = CCDelayTime:create(1)
        local cCallFunc2 = CCCallFuncN:create(clear)
        local cAcArr = CCArray:create()
        cAcArr:addObject(cDelay)
        cAcArr:addObject(cMoveTo)
        cAcArr:addObject(cCallFunc1)
        cAcArr:addObject(cDelay1)
        cAcArr:addObject(cCallFunc2)
        local cSeq = CCSequence:create(cAcArr)
        basePic:runAction(cSeq)
    end
end

function warTaleSubTaleSD:showSkillAndReward() 
    if self ~= nil and self.SRNode ~= nil then
		self.SRNode:removeFromParentAndCleanup(true)
		self.SRNode = nil
	end

	self.SRNode = CCNode:create()
	self.SRNode:setPosition(0,0)
	self.bgSp:addChild(self.SRNode,3)

    local titleBg = G_addSp(self.SRNode, ccp(self.bgW/2, self.bgH-70), "warTale_sdTitleBg.png", {childNum=1,anchorCcp=ccp(0.5, 1)})

    local btnY = G_getH(titleBg)/2
    local needRefresh = false
    local function showReward()
        if self.boxGlow then
            self.boxGlow:setVisible(false)
            -- self.boxGlow:setPosition(9999,9999)
        end
        if otherGuideMgr and otherGuideMgr.isGuiding then
            needRefresh = true
        end
        local function callBack()
            -- if needRefresh == true then
                self:closeNew()
            -- end
        end
        warTaleVoApi:showSubTaleAwardDialog(self.layerNum+1,self.dataTb.taleType,callBack,needRefresh)
    end
    local vo = warTaleVoApi:getVo()
    local cfg = warTaleVoApi:getCfg()
    local temp1 = G_addLb(titleBg, ccp(G_getW(titleBg)/2, btnY), getlocal("warTale_tScoreLb2",{warTaleVoApi:getSubScore(self.dataTb.taleType), getlocal("warTale_subName"..self.dataTb.taleType)}), G_getLS(20, 16), {anchorCcp = ccp(0.5, 0.5),childNum=2})
    self.starSp = G_addSp(titleBg, ccp(temp1:getPositionX()+G_getW(temp1)/2+10,btnY), "warTale_skStar.png", {anchorCcp=ccp(0,0.5),childNum=2})

    G_addScale9Sp(titleBg, ccp(G_getW(titleBg)/2, btnY), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(100, 40), {opacity=0,anchorCcp=ccp(0.5, 0.5),childNum=2,callFun=showReward,layerNum=self.layerNum,touchNum=9})

    -- 道具
    local spX = 25
    local c0Item = {me={c0000=1}}
    local spSize = 40
    local pInfo = FormatItem(c0Item)[1]
    local pIcon = G_getItemIcon(pInfo, spSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    pIcon:setTouchPriority(-(self.layerNum-1)*20-10)
    pIcon:setAnchorPoint(ccp(0, 0.5))
    pIcon:setPosition(ccp(spX, btnY))
    titleBg:addChild(pIcon, 5)
    self.c0Lb = G_addLb(titleBg, ccp(spX+spSize+5, btnY), "x"..FormatNumber(warTaleVoApi:getC0Num()), 20, {anchorCcp = ccp(0, 0.5),childNum=5})

    self.sScoreLb = temp1
    if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 166 or otherGuideMgr.curStep == 169) then
        needRefresh = true
		otherGuideMgr:toNextStep()
	end
    
    -- 奖励领取入口
    local boxSp = G_addSp(titleBg, ccp(395, btnY), "warTale_lBtnBox.png", {anchorCcp=ccp(0.5,0.5)})
    G_addScale9Sp(boxSp, ccp(G_getW(boxSp)/2, G_getH(boxSp)/2), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(50, 50), {opacity=0,anchorCcp=ccp(0.5,0.5),childNum=2,callFun=showReward,layerNum=self.layerNum,touchNum=9})

    self.boxGlow = G_addSp(boxSp, ccp(G_getW(boxSp), G_getH(boxSp)), "newNumBg.png" , {anchorCcp=ccp(0.5, 0.5)})
    local hasR = warTaleVoApi:checkHasSubTaleR(self.dataTb.taleType)
    self.boxGlow:setVisible(hasR == true)
    ---------技能--------
    for k, v in pairs(warTaleVoApi:getCfg().Tree[self.dataTb.taleType].skill) do
        local skillBg = G_addScale9Sp(self.SRNode, ccp(self.bgW/2,self.bgH-675-(k-1)*105), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(460, 95), {anchorCcp=ccp(0.5, 1)})
        
        local skillIconSize = 80
        local iconX = 10+skillIconSize/2
        -- 技能图标
        warTaleVoApi:getSkillIcon(skillBg, ccp(iconX, G_getH(skillBg)/2), v, skillIconSize, 1)

        local skillNameLb = G_addLb(skillBg, ccp(iconX*2, G_getH(skillBg)-15), getlocal("warTale_skillName_"..v).."  Lv."..warTaleVoApi:getSkillLv(v), G_getLS(20, 18), {anchorCcp = ccp(0, 1),childNum=2, fColor=ccc3(56,28,18)})
        local desTv = G_addLabelView(skillBg, self.layerNum, ccp(skillNameLb:getPositionX(),10), CCSizeMake(240, 40), getlocal("warTale_skillDesc_"..v,warTaleVoApi:getSkillDescParam(v,nil)), {fontsize=G_getLS(16,16), fColor=ccc3(56,28,18), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop, lbType="left"})
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
        desTv:setMaxDisToBottomOrTop(20)

        local function showActive()
            local function callBack()
                self:showSkillAndReward()
            end
            if warTaleVoApi:getSkillLv(v) < #warTaleVoApi:getCfg().skill[v] then
                warTaleVoApi:showActiveDialog(v,self.layerNum+1,self.dataTb.taleType,callBack)
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage60006"), 30)
            end
        end
        if warTaleVoApi:getCfg().skill[v][warTaleVoApi:getSkillLv(v)+1] then
            local btnX = G_getW(skillBg)-55
            local btnAc = G_addBtn(skillBg, self.layerNum, ccp(btnX, G_getH(skillBg)-35), getlocal("activation"), "warTale_sdbtn1.png", "warTale_sdbtn1.png", showActive, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=9})
            -- 消耗
            local costInfo = FormatItem(warTaleVoApi:getCfg().skill[v][warTaleVoApi:getSkillLv(v)+1].ccost)[1]
            local iconY = 20
            local costIconSize = 40
            local costSp = G_getItemIcon(costInfo, costIconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            costSp:setTouchPriority(-(self.layerNum-1)*20-9)
            costSp:setAnchorPoint(ccp(0, 0.5))
            costSp:setPosition(ccp(btnX-G_getW(btnAc)/2+5, iconY))
            skillBg:addChild(costSp, 1)

            local tempLb = G_addLb(skillBg, ccp(costSp:getPositionX()+costIconSize+5, iconY), "x"..costInfo.num, 20, {anchorCcp = ccp(0, 0.5),childNum=2})
            if warTaleVoApi:getP1Num() < tonumber(costInfo.num) then
                tempLb:setColor(ccc3(75, 24, 18))
            end
        end
    end
end