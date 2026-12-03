acBzldUpRewardDialog=newSmallDialog:new()

function acBzldUpRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acBzldUpRewardDialog:initOtherParams(params)
    -- 保存等级信息
    self.level = params.level or 1
end

function acBzldUpRewardDialog:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    -- self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)

     if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mask=CCLayerColor:create(ccc4(0,0,0,120))
    self.bgLayer:addChild(mask)

    local reawrdLayer = CCLayer:create()
    reawrdLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(reawrdLayer,2)

    local by = G_isIPad(248 - 176,248)
    -- 一行描述
    G_addLb(self.bgLayer, ccp(G_SW/ 2, by), getlocal("ac_kxdllj_lb1"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})

    -- 标题背景
    -- local title1 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_SH - 240),"ac_bzld_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, G_SH - 240),{anchorCcp = ccp(0.5,1)})
    local title1 = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 201),"ac_bzld_jlyl_bg.png",{anchorCcp = ccp(0.5,1)})
    -- 主标题：升级成功
    local label1 = G_addLb(title1,ccp(G_getW(title1) / 2,G_getH(title1) - 136),getlocal("decorateUpSucess"),G_getLS(22,20),{anchorCcp = ccp(0.5,0.5)})

    -- 副标题：当前升级为X级雷达
    local levelStr = getlocal("ac_bzld_current_level", {self.level})
    local label2 = G_addLb(title1,ccp(G_getW(title1) / 2,G_getH(title1) - 175),levelStr,G_getLS(18,16),{anchorCcp = ccp(0.5,0.5), fColor = ccc3(255,227,122)})

    -- "奖励预览"标题
    local rewardTitleStr = getlocal("ac_sjbzl_tab1")
    local rbg = G_addSp(title1,ccp(G_getW(title1) / 2,G_getH(title1) - 214),"ac_bzld_td_titleBg.png",{anchorCcp = ccp(0.5,1)})
    local label3 = G_addLb(rbg,getCenterPoint(rbg),rewardTitleStr,G_getLS(20,18),{anchorCcp = ccp(0.5,0.5), fColor111 = G_ColorYellowPro})

    -- 显示奖励图标（改为一行4个，与 acBzldRewardSD 保持一致）
    if self.dataTb and self.dataTb[1] then
        local rewardData = self.dataTb[1]
        local rd = FormatItem(rewardData, nil, true)

        -- 布局参数（与 acBzldRewardSD 保持一致）
        local itemW = 95              -- 道具图标宽度
        local eachRowIconNum = 4      -- 每行4个道具
        local iconInterval = 30       -- 道具间距
        local rowInterval = 120       -- 行间距

        local rdLen = #rd
        local rowNum = math.min(eachRowIconNum, rdLen)
        local rows = math.ceil(rdLen / rowNum)

        -- 计算起始位置（居中对齐）
        local iconBeginX = (G_SW - (rowNum * itemW) - (rowNum - 1) * iconInterval) / 2 + itemW / 2
        local iconBeginY = G_SH - 475 - itemW / 2  -- 从顶部开始的偏移

        for i = 1, rows do
            for j = 1, rowNum do
                local iconIndex = (i - 1) * rowNum + j
                if rd[iconIndex] then
                    local itemInfo = rd[iconIndex]
                    local iconX = iconBeginX + (j - 1) * (itemW + iconInterval)
                    local iconY = iconBeginY - (i - 1) * rowInterval

                    -- 使用 G_addItem2 显示道具（与 acBzldRewardSD 保持一致）
                    local showFdj = false
                    if itemInfo.type == "p" then
                        showFdj = true
                    end

                    G_addItem(reawrdLayer, self.layerNum, ccp(iconX, iconY), itemW, itemInfo, {
                        showFdj = showFdj,
                        anchorCcp = ccp(0.5, 0.5),
                        touchNum = 2,
                        isShowNum = true,
                        childNum = 1
                    })

                    -- 在道具图标下方显示积分（.extend）
                    if itemInfo.extend then
                        local score = itemInfo.extend
                        local scoreStr = "+" .. score
                        local scoreLb = GetTTFLabel(scoreStr, 20)
                        scoreLb:setAnchorPoint(ccp(0.5, 1))
                        scoreLb:setPosition(ccp(iconX, iconY - itemW / 2 + 1))
                        scoreLb:setColor(G_ColorGreen)
                        reawrdLayer:addChild(scoreLb)
                    end
                end
            end
        end
    end
end


function acBzldUpRewardDialog:dispose()
   
end




