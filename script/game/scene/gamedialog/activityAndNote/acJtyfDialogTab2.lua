-- 活动 军团研发 第2页 
acJtyfDialogTab2={}

function acJtyfDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJtyfDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acJtyfDialogTab2:initContent()

    G_addSp_noPlist(self.bgLayer, "public/acJtyf/acJtyf_bkg_2.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,nil,{acJtyfVoApi:getCfg("gLimit")}}
    local infoItem = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(0,0), 6, "ac_jtyf_tab2Info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5, labelCanScroll=true})
    infoItem:setPosition(G_SW-20, G_SH-190)

    local st1, et1 = acJtyfVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_acDateColor1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acJtyfVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_acDateColor2, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local descBgSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-230), "acJtyf_scoreBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=5})

    local aScoreWordLb = G_addLb(descBgSp, ccp(G_getW(descBgSp)/2-G_getLS(115,165),G_getH(descBgSp)/2+5), getlocal("ac_jtyf_aScore"), G_getLS(20,16), {anchorCcp=ccp(0,0), childNum=1, boldFlag=true})

    self.aScoreNumLb = G_addLb(descBgSp, ccp(G_getPx(aScoreWordLb)+G_getW(aScoreWordLb),G_getPy(aScoreWordLb)+G_getH(aScoreWordLb)/2), acJtyfVoApi:getScoreA(), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, boldFlag=true, fColor=ccc3(255,236,100)})

    local pScoreWordLb = G_addLb(descBgSp, ccp(G_getPx(aScoreWordLb),G_getH(descBgSp)/2-5), getlocal("ac_jtyf_pScore"), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", boldFlag=true})

    self.pScoreNumLb = G_addLb(descBgSp, ccp(G_getPx(pScoreWordLb)+G_getW(pScoreWordLb),G_getPy(pScoreWordLb)-G_getH(pScoreWordLb)/2), acJtyfVoApi:getScoreP(), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, boldFlag=true, fColor=ccc3(94,211,88)})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then -- 研发排行
            acJtyfVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 12 then -- 贡献奖励
            acJtyfVoApi:showDonateRwdSD(self.layerNum+1,self.parent)
        elseif tag == 13 then -- 提交报告
            acJtyfVoApi:showDonateSD(self.layerNum+1,self.parent)
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("ac_jtyf_rankBtn"), "acJtyf_btnRank.png", "acJtyf_btnRank.png", btnHandler, {useBtn6=true, textPosType=1, textWidth=100, touchNum=6, childNum=5, anchorCcp=ccp(0.5,0.5), tag=11})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(70, G_getLS(200, 100))
    self.rankBtnItem = btnItem1

    local btnItem2 = GetButtonItem6("acJtyf_btnReward.png",btnHandler,getlocal("ac_jtyf_donateRwdBtn"),G_getLS(20,16),37,100,1)
    btnItem2:setPosition(G_SW-G_getPx(btnItem1), G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)
    self.taskBtnItem = btnItem2

    local btnItem3 = GetButtonItem6("acJtyf_btnCommit.png",btnHandler,getlocal("ac_jtyf_commit"),G_getLS(20,16))
    btnItem3:setPosition(G_SW/2, G_getPy(btnItem1)-15)
    btnMenu:addChild(btnItem3)
    btnItem3:setTag(13)
end

function acJtyfDialogTab2:tick()
    if self and self.parent and self.parent:checkCanRefresh() == true then
        if acJtyfVoApi:checkRankCanReward() == true then
            if G_isNull(self.rankBtnItem) == false then
                G_addRedPointSp(self.rankBtnItem, ccp(60,60))
            end
        else
            if G_isNull(self.rankBtnItem) == false then
                G_removeRedPointSp(self.rankBtnItem)
            end
        end

        if acJtyfVoApi:checkTaskReward() == true then
            if G_isNull(self.taskBtnItem) == false then
                G_addRedPointSp(self.taskBtnItem, ccp(60,60))
            end
        else
            if G_isNull(self.taskBtnItem) == false then
                G_removeRedPointSp(self.taskBtnItem)
            end
        end

        if G_isNull(self.aScoreNumLb) == false then
            self.aScoreNumLb:setString(acJtyfVoApi:getScoreA())
        end

        if G_isNull(self.pScoreNumLb) == false then
            self.pScoreNumLb:setString(acJtyfVoApi:getScoreP())
        end
    end
end

function acJtyfDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acJtyf/acJtyf_bkg_2.jpg")
end