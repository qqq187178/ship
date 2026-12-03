-- 集结进攻 新版幸运宝箱奖励
acJjjgLuckyRSD_v1=newSmallDialog:new()

function acJjjgLuckyRSD_v1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJjjgLuckyRSD_v1:disposeOther()
    G_rj("public/acJjjg/ac_jjjg_bkg_v1.png")
end


function acJjjgLuckyRSD_v1:initContent()
    local appear = acJjjgVoApi:getAcVo().appear
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)
    self.titleLb:setVisible(false)

    -- 背景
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
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), opacity=100, childNum=0, childNum=2, layerNum=self.layerNum, opacity=0, touchNum=3, callFun=closeFunc})

    local botBg = G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_bkg_v1.png", ccp(self.dialogWidth/2,G_SH - 416), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=4})
    --幸运宝箱
    local titleLb = G_addWrapLb(botBg, ccp(520,346), getlocal("ac_jjjg_luckyBox"), G_getLS(30, 24), 330, {childNum=1,anchorCcp=ccp(0.5, 0.5),lbType="center"})
    --宝箱奖励预览
    local lbPreivew = G_addLb(botBg, ccp(466,270), getlocal("super_weapon_challenge_reward_preview"), G_getLS(20, 18), {fColor = ccc3(255,247,146),anchorCcp = ccp(0.5, 0.5),childNum=3,lbType="center"})
    -- 道具展示
    local leftTime, boxIndex = acJjjgVoApi:getBoxAppearLeftTime()
    local boxCfg = acJjjgVoApi:getAcCfg("boxList")[boxIndex]
    local rPool = acJjjgVoApi:getAcCfg(boxCfg.pool)
    self.reward = FormatItem(rPool, nil, true)

    -- 描述
    local lbColor = ccc3(0,0,0)
    local descLb = G_addLabelView(botBg, self.layerNum, ccp(40,100), CCSizeMake(G_getW(botBg)-200, 50), getlocal("ac_jjjg_luckyBoxDesc"), {fontsize=G_getLS(20,16), fColor=lbColor, childNum=3, lbType="left"})

    local tvH = 100
    self.cellHight = 90
    self.tvW = 290
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv1:setPosition(ccp(340,147))
    -- self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    botBg:addChild(self.tv1,1)
    self.botBg = botBg
    self:addSnowEff()
end

function acJjjgLuckyRSD_v1:addSnowEff()
    G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w15")
    G_ap("boatImage/pressedPkg/baseWallEffect/baseWallEffect_w15b")
    -- G_addOneEff(self.botBg,ccp(155,307),10,"base_wall_eff_6_",{childNum = 10,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},isblend=true,delay= 0.1})

    local effx = 190
    local effy = 308
    G_addOneEff(self.botBg, ccp(effx,effy), 10, "base_wall_w15_up", {delay = 0.1,scale=1, startIdx = 0, childNum=11,isblend=false})
    G_addOneEff(self.botBg, ccp(effx,effy), 10, "base_wall_w15_down", {delay = 0.1,scale=1, startIdx = 0, childNum=1,isblend=false})


    local playTb = {0,0,0,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,8,7,6,5,4,3,2,1,0,0,0,0,0,0,0,0,0,0,0}
    G_addOneEff(self.botBg, ccp(effx,effy), 60, "base_wall_w15_down_cxb", {delay = 0.1,scale=1, childNum=2-1,isblend=false, tag=3333+1, playTb=playTb})
    local playTb = {10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10}
    G_addOneEff(self.botBg, ccp(effx,effy), 60, "base_wall_w15_down_cx", {delay = 0.1,scale=1, childNum=3-1,isblend=false, tag=3333+2, playTb=playTb})

end

function acJjjgLuckyRSD_v1:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local eachLineNum =  SizeOfTable(self.reward)
    local itemWidth = 80
    local midW1=15

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward) --math.ceil(/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        -- tmpSize = CCSizeMake(self.tvW,self.cellHight)
        tmpSize = CCSizeMake(90,80)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local sx=G_getCenterSx(self.tvW, itemWidth, eachLineNum, midW1)

		-- for i = 1, eachLineNum, 1 do
			local itemIndex = idx + 1

            if self.reward[itemIndex] then
                local reward = self.reward[itemIndex]

				-- local posX = sx + (i-1)*(itemWidth + midW1)
				-- local posY = self.cellHight-5-itemWidth/2
                
				-- 奖励
				local function itemClick()
				-- 	propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
				-- 	return false
				end

				local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(40, 36)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-6)
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num),20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
				icon:addChild(numLabel, 1)
            end
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end