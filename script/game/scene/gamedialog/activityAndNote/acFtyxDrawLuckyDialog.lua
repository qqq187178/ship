acFtyxDrawLuckyDialog=newSmallDialog:new()

function acFtyxDrawLuckyDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.isClick = true
	return nc
end

function acFtyxDrawLuckyDialog:initOtherParams(params)
    self.type = params.type
end

function acFtyxDrawLuckyDialog:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    local mask=CCLayerColor:create(ccc4(0,0,0,120))
    self.bgLayer:addChild(mask)

    local str = "public/acFtyx/ac_ftyx_lucy_reward.png"
    self.VoApi = acFtyxVoApi
    if self.type and self.type == "jjry" then
        self.VoApi = acJjryVoApi
        str = "public/acJjry/ac_jjry_lucy_reward.png"
        local vo = self.VoApi:getAcVo()
        if vo and vo.appear and vo.appear >= 2 then
            str = "public/acJjry/ac_jjry_lucy_reward_v" ..vo.appear .. ".png"
        end
    end

    local floor = G_addSp_noPlist(self.bgLayer,str , ccp(0,G_SH-535), {anchorCcp=ccp(0,0)})

    local vo = self.VoApi:getAcVo()
    local boxCfg = vo.acCfg.luckyList[self.dataTb[1]]
    local str = getlocal("ac_ftyx_lottery_lucky_tips",{boxCfg.divideRate * 100})
    local label1 = G_addWrapLb(floor,ccp(G_SW / 2,130),str,G_getLS(22,18),300,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
    
    local gemNode = CCNode:create()
    gemNode:setAnchorPoint(ccp(0.5,0.5))
    gemNode:setContentSize(CCSizeMake(100,60))
    gemNode:setPosition(G_SW / 2,80)
    floor:addChild(gemNode)
    self.gemNode = gemNode

    local function goBtnCallback(x,y)
        if not self.isClick then
            return 
        end
        self.isClick = false
        if self.closeCallBack then
            self:closeCallBack()
        end
        self:close()
    end
    self:createGemNum(self.dataTb[2])
    local goBtn = G_addBtn(floor,self.layerNum + 1,ccp(G_SW / 2,0),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",goBtnCallback,{anchorCcp = ccp(0.5,0.5),touchNum = 6})
end

function acFtyxDrawLuckyDialog:createGemNum(txt)
    local x,y = G_getW(self.gemNode)/ 2,G_getH(self.gemNode) / 2
    if self.gemNode then
        self.gemNode:removeAllChildrenWithCleanup(true)
    end
    local num = txt
    local spPic = "vipDaily_number_"
    local sx = 0
    local len = string.len(num)
    local width = len * 0.8 * 20
    self.gemNode:setContentSize(CCSizeMake(width,60))
    local posXTb = G_getIconSequencePosx(2,23,width/2,len)
    for i=1,len do
        local scaleValue = 0.8
        local picStr=spPic..string.sub(num, i, i)..".png"
        local sp2=G_addSp(self.gemNode, ccp(posXTb[i],y), picStr, {anchorCcp=ccp(0.5, 0.5), scale=scaleValue})
        -- sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
    end
end

function acFtyxDrawLuckyDialog:dispose()
    G_rj("public/acFtyx/ac_ftyx_lucy_reward.png")
    G_rj("public/acFtyx/ac_jjry_lucy_reward.png")
    G_rj("public/acFtyx/ac_jjry_lucy_reward_v2.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




