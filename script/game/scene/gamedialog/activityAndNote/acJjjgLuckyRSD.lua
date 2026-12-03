-- 集结进攻 幸运宝箱奖励展示弹板
acJjjgLuckyRSD=newSmallDialog:new()

function acJjjgLuckyRSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJjjgLuckyRSD:disposeOther()
    G_rj("public/acJjjg/ac_jjjg_bkg1.png")
    
    local appear = acJjjgVoApi:getAcVo().appear
    if appear and appear > 1 then
        G_rj("public/acJjjg/ac_jjjg_v"..appear.."_bkg1.png")
        G_rj("public/acJjjg/ac_jjjg_v"..appear.."_sf.png")
    end
end


function acJjjgLuckyRSD:initContent()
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

    local botBg
    -- 光效
    if appear == 2 then
        botBg = G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_v2_bkg1.png", ccp(self.dialogWidth/2, self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=4})
        G_addOneEff(botBg, ccp(G_getW(botBg)*0.5, G_getH(botBg)-485), 9, "ac_jjjg_Eff_lightSd", {startIdx=0, delay = 0.1, scale = 2, childNum=1, anchorCcp=ccp(0.5, 0), isblend=false})
        local icon = G_addSp_noPlist(botBg, "public/acJjjg/ac_jjjg_v2_sf.png", ccp(0,0), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=4})
        local rTitle = G_addSp(botBg, ccp(457, G_getH(botBg)-150), "ac_jjjg_v2_tf.png",{anchorCcp=ccp(0.5, 1),childNum=1})
        local titleLb = G_addWrapLb(botBg, ccp(460, G_getH(botBg)-175), getlocal("ac_jjjg_luckyBox"), G_getLS(30, 24), 330, {childNum=1,anchorCcp=ccp(0.5, 0.5),lbType="center"})
    elseif appear == 3 then
        botBg = G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_v3_bkg1.png", ccp(self.dialogWidth/2, self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=4})
        local icon = G_addSp_noPlist(botBg, "public/acJjjg/ac_jjjg_v3_sf.png", ccp(321, G_getH(botBg)-453), {anchorCcp=ccp(0.5, 0), childNum=6, layerNum=self.layerNum, touchNum=4})
        local rTitle = G_addSp(botBg, ccp(475, G_getH(botBg)-150), "ac_jjjg_v3_tf.png",{anchorCcp=ccp(0.5, 1),childNum=1})
        local titleLb = G_addWrapLb(rTitle, ccp(130, G_getH(rTitle)-30), getlocal("ac_jjjg_luckyBox"), G_getLS(30, 24), 330, {childNum=1,anchorCcp=ccp(0.5, 0.5),lbType="center"})

        -- 界面下雪特效
        self:addSnowEff(botBg)
    else
        -- 幸运宝箱标题
        botBg = G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_bkg1.png", ccp(self.dialogWidth/2, self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=4})
        G_addOneEff(botBg, ccp(G_getW(botBg)*0.5, G_getH(botBg)-510), 9, "ac_jjjg_Eff_lightSd", {startIdx=0, delay = 0.1, scale = 2, childNum=2, anchorCcp=ccp(0.5, 0), isblend=false})
        local rTitle = G_addSp(botBg, ccp(G_SW-180, G_getH(botBg)-110), "ac_jjjg_sdNameBg.png",{anchorCcp=ccp(0.5, 1)})
        local titleLb = G_addWrapLb(rTitle, ccp(200, G_getH(rTitle)/2), getlocal("ac_jjjg_luckyBox"), G_getLS(30, 24), 330, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=ccc3(238, 214, 186)})
    end
   
    -- 宝箱奖励预览
    local lbPreivew = G_addLb(botBg, ccp(G_getW(botBg)/2, G_getH(botBg)-487 ), getlocal("super_weapon_challenge_reward_preview"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5),childNum=3})

    -- 道具展示
    local leftTime, boxIndex = acJjjgVoApi:getBoxAppearLeftTime()
    local boxCfg = acJjjgVoApi:getAcCfg("boxList")[boxIndex]
    local rPool = acJjjgVoApi:getAcCfg(boxCfg.pool)
    self.reward = FormatItem(rPool, nil, true)

    -- 描述
    local lbColor = ccc3(168,127,93)
    if appear == 3 then
        lbPreivew:setColor(ccc3(243, 209, 92))
        lbPreivew:setPositionY(G_getH(botBg)-486)
        lbColor = G_ColorWhite
    end
    local descLb = G_addLabelView(botBg, self.layerNum, ccp(100, 15), CCSizeMake(G_getW(botBg)-200, 50), getlocal("ac_jjjg_luckyBoxDesc"), {fontsize=G_getLS(20,16), fColor=lbColor, childNum=3, lbType="left"})


    -- tv
    self.tvBg = G_addScale9Sp(botBg, ccp(75, 70), "ac_jjjg_tvBg.png",CCRect(5, 12, 1, 1), CCSizeMake(G_getW(botBg)-75*2, 130), {anchorCcp=ccp(0, 0)})

    local tvH = G_getH(self.tvBg)-10
    self.cellHight = 90
    self.tvW = G_getW(self.tvBg)
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv1:setPosition(ccp(0, 5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.tvBg:addChild(self.tv1,1)

    -- G_addLb(botBg, ccp(G_getW(botBg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

end

function acJjjgLuckyRSD:addSnowEff(parent)
    local sx = -5
    local snowPosx, snowPosY = 424+sx, G_getH(parent)/2+105
    local sy = snowPosY - (G_SH-379)

    local glowPos = {
        {ccp(90+sx, G_SH-512+sy), {0,1,2,3,4,5,6,7,8,9}},
        {ccp(423+sx, G_SH-512+sy), {3,4,5,6,7,8,9,0,1,2}},
        {ccp(538+sx, G_SH-496+sy), {6,7,8,9,0,1,2,3,4,5}}
    }
    local starPos = {
        ccp(85+sx, G_SH-471+sy),ccp(422+sx, G_SH-472+sy),ccp(542+sx, G_SH-460+sy)
    }
    -- 下雪
    local snowSp = G_addOneEff(parent,ccp(snowPosx, snowPosY),9,"ac_jjjg_Eff_snow",{delay=0.2 ,startIdx=0, scale=2, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=5})

    -- for i = 1, 3, 1 do
    --     -- 星星glow
    --     local playTb=glowPos[i][1][2]
    --     G_addOneEff(parent,glowPos[i][1],10,"ac_jjjg_Eff_starGlow",{startIdx=1, anchorCcp=ccp(0.5,0.5),delay=0.2,scale=1,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}, playTb=playTb})
    --     -- 星星
    --     G_addOneEff(parent,starPos[i],9,"ac_jjjg_Eff_star"..i.."_",{startIdx=0, anchorCcp=ccp(0.5,0.5),delay=0.2,scale=1,childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- end
end

function acJjjgLuckyRSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local eachLineNum = 5
    local itemWidth = 80
    local midW1=15

    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.tvW,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local sx=G_getCenterSx(self.tvW, itemWidth, eachLineNum, midW1)

		for i = 1, eachLineNum, 1 do
			local itemIndex = idx*eachLineNum+i

            if self.reward[itemIndex] then
                local reward = self.reward[itemIndex]

				local posX = sx + (i-1)*(itemWidth + midW1)
				local posY = self.cellHight-5-itemWidth/2
                
				-- 奖励
				local function itemClick()
				-- 	propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
				-- 	return false
				end

				local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-6)
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num),20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
				icon:addChild(numLabel, 1)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end