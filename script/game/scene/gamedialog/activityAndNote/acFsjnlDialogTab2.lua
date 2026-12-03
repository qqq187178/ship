-- 活动仿生聚能炉 第2页 任务
acFsjnlDialogTab2={}

function acFsjnlDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage3")
	return nc
end

function acFsjnlDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acFsjnlDialogTab2:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acFsjnl/acFsjnl_bkg_2.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acSuperEquipLimit_bottom.png", {anchorCcp=ccp(0.5,0),childNum=0})

    local cfg = acFsjnlVoApi:getCfg("dtask")
    for k, v in pairs(cfg) do
        self:addTaskCell(v)
    end

end

function acFsjnlDialogTab2:addTaskCell(params)
    
    
    local taskIdx = params[1].tab
    local tmpSp = tolua.cast(self.bgLayer:getChildByTag(1000+taskIdx))
    if tmpSp then
        tmpSp:removeFromParentAndCleanup(true)
        tmpSp = nil
    end

    local taskKey = params[1].key
    local score = acFsjnlVoApi:getTaskSchedule(taskKey)
    local posTb = {ccp(320,G_SH-170),ccp(210,G_SH-425),ccp(502,G_SH-425),ccp(174,G_SH-690),ccp(466,G_SH-690)}
    local barWidthTb = {362,250,125,195,195}
    local taskLv, curExp, lvUpNeed, taskCfg = acFsjnlVoApi:getTaskLv(taskIdx)
    local isMaxLv = taskLv >= #params

    local bgSp = G_addSp(self.bgLayer, posTb[taskIdx], "acFsjnl_taskIcon_"..taskIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, tag=1000+taskIdx})

    local bgWidth = G_getW(bgSp)
    local bgHeight = G_getH(bgSp)
    local effPosTb = {ccp(155,bgHeight-90),ccp(90,bgHeight-95),ccp(95,bgHeight-135),ccp(85,bgHeight-100),ccp(75,bgHeight-100)}
    local effScaleTb = {1,1,1,0.7,0.8}
    G_addOneEff(bgSp, effPosTb[taskIdx], 10, "acFsjnl_taskEff_", {delay=0.1,childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=effScaleTb[taskIdx]})

    local taskDescLb = G_addWrapLb(bgSp, ccp(bgWidth-5,bgHeight-5), acFsjnlVoApi:getTaskDescStr(taskCfg), G_getLS(20,16), bgWidth/2, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top"})

    local lvStr = getlocal("buffLv",{G_LV()..taskLv})
    if isMaxLv then
        lvStr = lvStr .. getlocal("hero_honor_level_max")
    end
    local taskLvLb = G_addWrapLb(bgSp, ccp(10, 30), lvStr, G_getLS(20,16), 200, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom", fColor=isMaxLv and G_ColorEquipGreen or G_ColorWhite})

    local barWidth = barWidthTb[taskIdx]
    local proBar = AddProgramTimer(bgSp,ccp(G_getPx(taskLvLb)+barWidth/2, G_getPy(taskLvLb)-5-8),211,222,nil,"newUI_proBkg4.png","newUI_pro4.png",233,barWidth/274,1,nil,nil,3)
    proBar:setPercentage((curExp/lvUpNeed)*100)

    G_addWrapLb(bgSp, ccp(G_getPx(proBar), G_getPy(proBar)), getlocal("ac_redbagback_lb3",{curExp, lvUpNeed}), 18, 200, {anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})
    

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function callBack()
            self:addTaskCell(params)
        end
        acFsjnlVoApi:showTaskRwdSD(self.layerNum+1,self,tag-10,callBack)
    end

    local btnItem = G_addBtn(bgSp, self.layerNum, ccp(bgWidth-5, G_getPy(taskLvLb)+5), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {useBtn6=true, tag=10+taskIdx, anchorCcp=ccp(1,0.5), touchNum=6})
    if acFsjnlVoApi:checkTaskIdxCanReward(taskIdx) == true then
        G_addRedPointSp(btnItem,ccp(47,47))
    end
end

function acFsjnlDialogTab2:refreshTaskSchedule()
    local cfg = acFsjnlVoApi:getCfg("dtask")
    if cfg and cfg[5] then
        self:addTaskCell(cfg[5])
    end
end

function acFsjnlDialogTab2:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acFsjnl/acFsjnl_bkg_1.jpg")
    G_rp("public/acFsjnl/acFsjnlImage3")
end
