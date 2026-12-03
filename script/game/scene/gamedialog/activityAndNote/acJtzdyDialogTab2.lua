-- 活动 军团总动员 第2页 个人排行
acJtzdyDialogTab2={}
function acJtzdyDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self


	return nc
end

function acJtzdyDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initContent()
	return self.bgLayer
end

function acJtzdyDialogTab2:initContent()

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 40), "acJtzdy_rankBottomBg.png", CCRect(14, 9, 2, 2), CCSizeMake(G_SW-10, 80), {layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=10})
    G_addWrapLb(self.bgLayer, ccp(30, 40), getlocal("ac_jtzdy_rankRewardTip"), G_getLS(22,18), 400, {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center",childNum=1})

    local function displayRewardHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acJtzdyVoApi:openRewardShow(self.layerNum+1,self,1)
    end
    local displayItem = G_addBtn(bottomBg, self.layerNum, ccp(G_getW(bottomBg)-170, 40), getlocal("ac_ryml_tab1"), "newUI_btn4.png", "newUI_btn4.png", displayRewardHandler, {touchNum=7, childNum=1})

    self:initTableView()

end

function acJtzdyDialogTab2:initTableView()
    if self.tv==nil then

        self.tvData = acJtzdyVoApi:getRankListP()
        self.tvNum = SizeOfTable(self.tvData)
        self.posXTb = {60, 225, 420, 550}
        self.widthTb = {80, 165, 100, 150}
        local strTb = {getlocal("rank"), getlocal("ac_smpm_lb5"), getlocal("serverwar_point"), getlocal("ac_jtzdy_taskGet")}
        for k,v in pairs(strTb) do
            G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], self.parent:getHeight()-10), v, G_getLS(22,18), self.widthTb[k], {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
        end
        G_addScale9Sp(self.bgLayer, ccp(G_SW/2,self.parent:getHeight()-10), "acJtzdy_addTimesBg.png", CCRect(13,13,2,2), CCSizeMake(G_SW-30,30), {anchorCcp=ccp(0.5,0.5), childNum=2})

        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tvHeight = self.parent:getHeight()-30-85
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,tvHeight),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(0,85)
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)

        self.noDataLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 85+tvHeight/2), getlocal("serverWarLocal_noData"), G_t4, 400, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
    else
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.tvNum < 1 then
        self.noDataLb:setVisible(true)
    else
        self.noDataLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acJtzdyDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,112)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.tvData[cellIdx]
        local textTb = {cellIdx, cellData[2], cellData[6], getlocal("ac_redbagback_lb3",{cellData[7],cellData[8]})}
        local cellBg = G_addSp(cell, ccp(G_SW/2, 56), cellIdx<4 and "acJtzdy_rankCell"..cellIdx..".png" or "acJtzdy_rankCell.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        for k,v in pairs(self.posXTb) do
            if k == 1 and cellIdx < 4 then
            else
                if k == 2 then
                    self:addUserHeadSp(cellBg,cellData[3],cellData[4],cellData[5])
                    G_addWrapLb(cellBg, ccp(180, G_getH(cellBg)/2), textTb[k], G_getLS(20,16), self.widthTb[k], {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center",childNum=1})
                else
                    G_addWrapLb(cellBg, ccp(v-15, G_getH(cellBg)/2), textTb[k], G_getLS(20,16), self.widthTb[k], {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=1})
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

function acJtzdyDialogTab2:addUserHeadSp(parent,pic,border,add)
    local params = {}
    params.headWidth = 80
    params.posX = 90
    params.posY = 93.5
    params.parent = parent
    params.pic = pic
    params.border = border
    params.add = add
    return G_addPhotoCommon(params)
end

function acJtzdyDialogTab2:dispose()

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
