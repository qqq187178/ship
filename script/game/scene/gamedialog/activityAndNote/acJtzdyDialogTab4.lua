-- 活动 军团总动员 第4页 里程碑
acJtzdyDialogTab4={}
function acJtzdyDialogTab4:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJtzdyDialogTab4:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTableView()
	return self.bgLayer
end

function acJtzdyDialogTab4:initTableView()
    if self.isRefreshing == true then
        do return end
    end
    self.isRefreshing = true
    if self.tv==nil then
        self.tvData = acJtzdyVoApi:getCfg("lvList")[acJtzdyVoApi:getStage()]
        self.tvNum = SizeOfTable(self.tvData)

        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.parent:getHeight()),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        self.tv:setPosition(0,0)
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    else
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self.isRefreshing = false
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acJtzdyDialogTab4:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,130)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.tvData[idx + 1]
        local cellBg = G_addScale9Sp(cell, ccp(G_SW/2, 65), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 125), {opacity=0, layerNum=self.layerNum, touchNum=2, anchorCcp=ccp(0.5, 0.5)})
        
        local lvBgPic = acJtzdyVoApi:checkLvRewardStatus(cellData.lv,1,true) == 0 and 0 or 1
        local lvBgSp = G_addSp(cellBg, ccp(15,G_getH(cellBg)/2), "acJtzdy_lvBg"..lvBgPic..".png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})

        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2, G_getH(lvBgSp)*3/4-5), G_LV()..cellData.lv, 24, 100, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=1})
        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2, G_getH(lvBgSp)/4+5), getlocal("ac_yjxd_rank_score",{cellData.score}), G_getLS(18,16), 100, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=1})

        local function clickHandlerA(p1,p2,tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local rType = tag - 10
                if acJtzdyVoApi:checkLvRewardStatus(cellData.lv, rType) == 1 then
                    local function requestCallBack()
                        self:initTableView()
                    end
                    acJtzdyVoApi:requestRewardLv(requestCallBack,cellData.lv,rType)
                end
            end
        end

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local aRewardTb = FormatItem(cellData.r1,nil,true)
        local aRewradBg = G_addSp(cellBg, ccp(G_getPx(lvBgSp)+G_getW(lvBgSp)+20,G_getH(cellBg)/2), "acJtzdy_lvRwdBg1.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        local aIconPosX = G_getIconSequencePosx(2,G_getW(aRewradBg)/#aRewardTb,G_getW(aRewradBg)/2,#aRewardTb)
        for k,v in pairs(aRewardTb) do
            G_addItem(aRewradBg, self.layerNum, ccp(aIconPosX[k],G_getH(aRewradBg)/2), 65, v, {callFun=checkTvScroll, isShowNum=true, touchNum=3, anchorCcp=ccp(0.5,0.5), childNum=4})
            if acJtzdyVoApi:checkLvRewardStatus(cellData.lv, 1) == 1 then
                G_addScale9Sp(aRewradBg, getCenterPoint(aRewradBg), "acJtzdy_lvRwdStatus1.png", CCRect(90, 46, 2, 2), CCSizeMake(G_getW(aRewradBg), G_getH(aRewradBg)), {childNum=10,touchNum=4,layerNum=self.layerNum,tag=11,callFun=clickHandlerA,anchorCcp=ccp(0.5, 0.5)})
            elseif acJtzdyVoApi:checkLvRewardStatus(cellData.lv, 1) == 2 then
                G_addScale9Sp(aRewradBg, getCenterPoint(aRewradBg), "acJtzdy_lvRwdStatus2.png", CCRect(44, 25, 2, 2), CCSizeMake(G_getW(aRewradBg), G_getH(aRewradBg)), {opacity=105,childNum=10,anchorCcp=ccp(0.5, 0.5)})
            end
        end

        local pRewardTb = FormatItem(cellData.r2,nil,true)
        local pRewradBg = G_addSp(cellBg, ccp(G_getPx(aRewradBg)+G_getW(aRewradBg)+10,G_getH(cellBg)/2), "acJtzdy_lvRwdBg2.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        local pIconPosX = G_getIconSequencePosx(2,G_getW(pRewradBg)/#pRewardTb,G_getW(pRewradBg)/2,#pRewardTb)
        for k,v in pairs(pRewardTb) do
            G_addItem(pRewradBg, self.layerNum, ccp(pIconPosX[k],G_getH(pRewradBg)/2), 65, v, {callFun=checkTvScroll, isShowNum=true, touchNum=3, anchorCcp=ccp(0.5,0.5), childNum=4})
            if acJtzdyVoApi:checkLvRewardStatus(cellData.lv, 2) == 1 then
                G_addScale9Sp(pRewradBg, getCenterPoint(pRewradBg), "acJtzdy_lvRwdStatus1.png", CCRect(90, 46, 2, 2), CCSizeMake(G_getW(pRewradBg), G_getH(pRewradBg)), {childNum=10,touchNum=4,layerNum=self.layerNum,tag=12,callFun=clickHandlerA,anchorCcp=ccp(0.5, 0.5)})
            elseif acJtzdyVoApi:checkLvRewardStatus(cellData.lv, 2) == 2 then
                G_addScale9Sp(pRewradBg, getCenterPoint(pRewradBg), "acJtzdy_lvRwdStatus2.png", CCRect(90, 46, 2, 2), CCSizeMake(G_getW(pRewradBg), G_getH(pRewradBg)), {opacity=105,childNum=10,anchorCcp=ccp(0.5, 0.5)})
            else
                if acJtzdyVoApi:getScoreP() < acJtzdyVoApi:getCfg("lvList")[acJtzdyVoApi:getStage()][cellData.lv].pScore then
                    local lbBg = G_addSp(pRewradBg, getCenterPoint(pRewradBg), "acJtzdy_lvRwdStatus0.png", {opacity=255, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
                    G_addWrapLb(lbBg, ccp(G_getW(lbBg)/2, 14), getlocal("ac_jtzdy_lvRwdPrompt",{cellData.pScore}), G_getLS(20,16), G_getW(pRewradBg), {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=1})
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

function acJtzdyDialogTab4:dispose()

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
