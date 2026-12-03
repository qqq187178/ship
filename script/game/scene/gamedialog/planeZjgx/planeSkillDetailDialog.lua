planeSkillDetailDialog=newSmallDialog:new()

function planeSkillDetailDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function planeSkillDetailDialog:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self:initSkillDetail(self.dataTb.sid)
end

function planeSkillDetailDialog:initSkillDetail(sid)

    self.sid = sid
	local skillCfg=planeZjgxVoApi:getNewSkillCfg()
	local skillData=skillCfg.skill[sid]
	local skillType=skillData.type -- 0:被动技能，1:主动技能

    local fontSize = G_getLS(20, 18)
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-10,self.bgSize.height-65))
    tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setPosition(self.bgSize.width/2,self.bgSize.height-50)
    tvBg:setOpacity(0)
    self.bgLayer:addChild(tvBg)

    local tvTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvTitleBg:setContentSize(CCSizeMake(tvBg:getContentSize().width,45))
    tvTitleBg:setAnchorPoint(ccp(0.5,1))
    tvTitleBg:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height)
    tvTitleBg:setOpacity(0)
    tvBg:addChild(tvTitleBg)

    local tvSize=CCSizeMake(tvBg:getContentSize().width,tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height-5)
    local cellW,cellH=tvSize.width,45

    if skillType==0 then
    	local label1=GetTTFLabel(getlocal("RankScene_level"),fontSize)
    	local label2=GetTTFLabel(getlocal("plane_skill_total_effect"),fontSize)
    	label1:setPosition(tvTitleBg:getContentSize().width*0.2,tvTitleBg:getContentSize().height*0.5)
    	label2:setPosition(tvTitleBg:getContentSize().width*0.7,tvTitleBg:getContentSize().height*0.5)
        label1:setColor(G_subTitleColor)
        label2:setColor(G_subTitleColor)
        tvTitleBg:addChild(label1)
    	tvTitleBg:addChild(label2)
    elseif skillType==1 then
    	local str3,str4="",""
    	local data=skillData.lvinfo[1]
    	if data then
    		if data.addBox then
                if sid == "s5" then
        			str3=getlocal("tanke")..getlocal("help3_t3_t2")
        			str4=getlocal("num")
        			for k, v in pairs(skillData.lvinfo) do
        				local _lbH=0
    	    			for k, v in pairs(data.addBox.pool[3]) do
    	    				local tid=RemoveFirstChar(Split(v[1],"_")[2])
    	    				local lb=GetTTFLabel(getlocal(tankCfg[tonumber(tid)].name),fontSize)
    	    				_lbH=_lbH+lb:getContentSize().height
    	    			end
    	    			if _lbH>cellH then
    	    				cellH=_lbH+10
    	    			end
        			end
                -- elseif sid == "s35" then
                --     str3=getlocal("prizePool")
                --     str4=getlocal("num")
                --     for k, v in pairs(skillData.lvinfo) do
                --         local _lbH=0
                --         for i, j in pairs(data.addBox.pool[3]) do
                --             local pid=Split(j[1],"_")[2]
                --             -- local lb=GetTTFLabel(getlocal(propCfg[pid].name),fontSize)
                --             local lb=GetTTFLabelWrap(getlocal(propCfg[pid].name),G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                --             _lbH=_lbH+lb:getContentSize().height
                --         end
                --         if _lbH>cellH then
                --             cellH=_lbH+10
                --         end
                --     end
                end
    		elseif data.hitFly then
    			str3=getlocal("player_boom_name")
    			str4=getlocal("plunder_num")
    		elseif data.addTroops then
    			str3=getlocal("time_of_duration")
    			str4=getlocal("lifting_capacity")
    		elseif data.killProtect then
    			str3=getlocal("enemyLost_text")
    			str4=getlocal("myLost_text")
            -- elseif data.shadow then
            --     str3=getlocal("tactical_effect_lb")
            --     str4=getlocal("time_of_duration")
            --     local lb=GetTTFLabelWrap(getlocal("shadow_effectStr_3"),G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            --     local _lbH=lb:getContentSize().height
            --     if _lbH>cellH then
            --         cellH=_lbH+10
            --     end
            -- elseif data.funeral then
            --     str3=getlocal("time_of_duration")
            --     str4=getlocal("lostTransitionStr")
            -- elseif data.cheerUp then
            --     str3=getlocal("attributePoolStr")
            --     str4=getlocal("num")
            --     for k, v in pairs(skillData.lvinfo) do
            --         local _lbH=0
            --         for i, j in pairs(data.cheerUp.pool[3]) do
            --             local attId=j[2]
            --             -- local lb=GetTTFLabel(getlocal(propCfg[pid].name),fontSize)
            --             local lb=GetTTFLabelWrap(getlocal(buffEffectCfg[buffKeyMatchCodeCfg[attId]].name),G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            --             _lbH=_lbH+lb:getContentSize().height
            --         end
            --         if _lbH>cellH then
            --             cellH=_lbH+10
            --         end
            --     end
    		end
    	end
    	local label1=GetTTFLabel(getlocal("RankScene_level"),fontSize)
    	local label2=GetTTFLabel(getlocal("skill_cd"),fontSize)
    	-- local label3=GetTTFLabel(str3,fontSize)
        local label3=GetTTFLabelWrap(str3,fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    	-- local label4=GetTTFLabel(str4,fontSize)
        local label4=GetTTFLabelWrap(str4,fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    	label1:setPosition(tvTitleBg:getContentSize().width*0.1,tvTitleBg:getContentSize().height*0.5)
    	label2:setPosition(tvTitleBg:getContentSize().width*0.3,tvTitleBg:getContentSize().height*0.5)
    	label3:setPosition(tvTitleBg:getContentSize().width*0.57,tvTitleBg:getContentSize().height*0.5)
    	label4:setPosition(tvTitleBg:getContentSize().width*0.83,tvTitleBg:getContentSize().height*0.5)
        label1:setColor(G_subTitleColor)
        label2:setColor(G_subTitleColor)
        label3:setColor(G_subTitleColor)
        label4:setColor(G_subTitleColor)
        tvTitleBg:addChild(label1)
    	tvTitleBg:addChild(label2)
    	tvTitleBg:addChild(label3)
    	tvTitleBg:addChild(label4)
    end

    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(skillData.lvinfo)
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg3.png",CCRect(14,14,1,1),function()end)
            cellBg:setContentSize(CCSizeMake(cellW,cellH))
            cellBg:setPosition(cellW/2,cellH/2)
            cell:addChild(cellBg)

            if index%2==0 then
                cellBg:setOpacity(255)
            else
                cellBg:setOpacity(0)
            end
            if skillType==0 then
            	local label1=GetTTFLabel(tostring(index+1),fontSize)
            	-- local label2=GetTTFLabel(planeZjgxVoApi:getNewSkillDesc(sid,index+1),fontSize)
                local label2=GetTTFLabelWrap(planeZjgxVoApi:getNewSkillDesc(sid,index+1),G_getLS(fontSize,fontSize-4),CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            	label1:setPosition(cellW*0.2,cellH*0.5)
		    	label2:setPosition(cellW*0.7,cellH*0.5)
		    	cell:addChild(label1)
		    	cell:addChild(label2)
		    elseif skillType==1 then
		    	local data=skillData.lvinfo[index+1]
		    	local str3,str4="",""
		    	if data then
		    		if data.addBox then
                        if self.sid == "s5" then
    		    			str3={}
    		    			for k, v in pairs(data.addBox.pool[3]) do
    		    				local tid=RemoveFirstChar(Split(v[1],"_")[2])
    		    				table.insert(str3,getlocal(tankCfg[tonumber(tid)].name))
    		    			end
    		    			str4=tostring(data.addBox.num*2)
                        elseif self.sid == "s35" then
                            str3={}
                            for k, v in pairs(data.addBox.pool[3]) do
                                local pid=Split(v[1],"_")[2]
                                table.insert(str3,getlocal(propCfg[pid].name))
                            end
                            str4=tostring(data.addBox.num)
                        end
		    		elseif data.hitFly then
		    			str3=(data.hitFly.prosperous*100).."%"
                        str4=GetTimeStr(data.hitFly.haveTime,true)
		    		elseif data.addTroops then
		    			str3=GetTimeStr(data.buffTime,true)
		    			str4=tostring(data.addTroops.num)
		    		elseif data.killProtect then
		    			str3=(data.killProtect.enemyLost*100).."%"
		    			str4=(data.killProtect.myLost*100).."%"
                    elseif data.shadow then
                        str3=getlocal("shadow_effectStr_"..(index+1))
                        str4=GetTimeStr(data.buffTime,true)
                    elseif data.funeral then
                        str3=GetTimeStr(data.buffTime,true)
                        str4=(data.funeral.rescue*100).."%"
                    elseif data.cheerUp then
                        str3={}
                        for k, v in pairs(data.cheerUp.pool[3]) do
                            local attId=v[2]
                            table.insert(str3,getlocal(buffEffectCfg[buffKeyMatchCodeCfg[attId]].name))
                        end
                        str4=tostring(data.cheerUp.num)
		    		end
		    	end

		    	local label1=GetTTFLabel(tostring(index+1),fontSize)
		    	local label2=GetTTFLabel(GetTimeStr(data.cd,true),fontSize)
		    	local label4=GetTTFLabel(str4,fontSize)
		    	label1:setPosition(cellW*0.1,cellH*0.5)
		    	label2:setPosition(cellW*0.3,cellH*0.5)
		    	label4:setPosition(cellW*0.83,cellH*0.5)
		    	cell:addChild(label1)
		    	cell:addChild(label2)
		    	cell:addChild(label4)

		    	if type(str3)=="table" then
		    		-- local _posY=cellH/(SizeOfTable(str3)+1)
                    local _posY=cellH-5
		    		for k, v in pairs(str3) do
		    			local label3
                        if self.sid == "s5" then
                            label3=GetTTFLabelWrap(v,G_getLS(fontSize,fontSize-6),CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        elseif self.sid == "s35" then
                            label3=GetTTFLabelWrap(v,G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        elseif self.sid == "s40" then
                            label3=GetTTFLabelWrap(v,G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        end
		    			label3:setPosition(cellW*0.57,_posY-label3:getContentSize().height/2)
		    			cell:addChild(label3)
		    			_posY=_posY-label3:getContentSize().height
		    		end
		    	else
		    		local label3
                    if data.shadow then
                        label3=GetTTFLabelWrap(str3,G_getLS(fontSize,fontSize-6),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    else
                        label3=GetTTFLabel(str3,fontSize)
                    end
		    		label3:setPosition(cellW*0.57,cellH*0.5)
		    		cell:addChild(label3)
		    	end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0,3)
    tvBg:addChild(tv)

end